"""E2/E3: mesh (.glb/.obj, vertex colours) -> quarter-view 8 directions + top view pixel sprites.

Pure numpy software rasterizer (no GPU / GL), orthographic camera, cel shading.
Two outputs per view:
  native  : rasterized directly at the target size, one sample per pixel centre (no downsampling)
  cleaned : rasterized at 4x, reduced by block majority (pixel-roster style), then outline
Optional --voxel N: voxelize the mesh to N cells on its longest axis first (E3), keep the colour of the
nearest surface point per voxel, and render the cubes.

usage: python -I mesh2pixel.py MESH OUT_PREFIX [--h 48] [--elev 35] [--up y|z] [--yaw0 0] [--voxel 0]
"""
import argparse, math
import numpy as np
import trimesh
from PIL import Image

OUTLINE = np.array([34, 24, 28], np.uint8)


def load(path, up):
    """-> list of frames (v, f, face_rgb). .npz = posed frames from bpy_frames.py (already y-up)."""
    if path.endswith(".npz"):
        d = np.load(path)
        frames = [(d[f"v{k}"].astype(float), d[f"f{k}"], d[f"c{k}"].astype(float)) for k in range(int(d["n"]))]
    else:
        m = trimesh.load(path, force="mesh")
        v = np.asarray(m.vertices, float)
        if up == "z":  # convert to y-up
            v = v[:, [0, 2, 1]] * [1, 1, -1]
        if m.visual.kind == "vertex":
            vc = np.asarray(m.visual.vertex_colors)[:, :3].astype(float)
        elif m.visual.kind == "texture":
            vc = np.asarray(m.visual.to_color().vertex_colors)[:, :3].astype(float)
        else:
            vc = np.full((len(v), 3), 180.0)
        f = np.asarray(m.faces)
        frames = [(v, f, vc[f].mean(1))]
    allv = np.concatenate([fr[0] for fr in frames])
    c = (allv.min(0) + allv.max(0)) / 2
    sc = np.abs(allv - c).max()
    return [((v - c) / sc, f, fc) for v, f, fc in frames]


def voxelize(v, f, fc, n):
    mesh = trimesh.Trimesh(v, f, process=False)
    pitch = 2.0 / n
    vg = mesh.voxelized(pitch).fill()
    centers = vg.points
    # colour: nearest vertex colour
    from scipy.spatial import cKDTree
    _, idx = cKDTree(v[f].mean(1)).query(centers)
    cols = fc[idx]
    boxes, colors = [], []
    occ = set(map(tuple, np.round(centers / pitch).astype(int)))
    for c, col in zip(centers, cols):
        k = tuple(np.round(c / pitch).astype(int))
        # skip fully hidden voxels
        if all((k[0] + dx, k[1] + dy, k[2] + dz) in occ for dx, dy, dz in
               [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)]):
            continue
        b = trimesh.creation.box(extents=[pitch] * 3)
        b.apply_translation(c)
        boxes.append(b); colors.append(np.repeat(col[None], len(b.vertices), 0))
    m = trimesh.util.concatenate(boxes)
    vc = np.concatenate(colors)
    return np.asarray(m.vertices), np.asarray(m.faces), vc[np.asarray(m.faces)].mean(1)


def smooth_frame(v, f, fc, iters):
    """laplacian-smooth geometry and per-vertex colour (AI meshes from marching cubes are noisy)."""
    if iters <= 0:
        return v, f, fc
    m = trimesh.Trimesh(v, f, process=False)
    nb = m.vertex_neighbors
    vc = np.zeros((len(v), 3)); cnt = np.zeros(len(v))
    for i in range(3):
        np.add.at(vc, f[:, i], fc); np.add.at(cnt, f[:, i], 1)
    vc /= np.maximum(cnt, 1)[:, None]
    deg = np.array([len(n) for n in nb]); idx = np.repeat(np.arange(len(v)), deg); nbf = np.concatenate([np.asarray(n, int) for n in nb])
    for _ in range(iters):
        acc = np.zeros_like(v); np.add.at(acc, idx, v[nbf]); v = 0.5 * v + 0.5 * acc / np.maximum(deg, 1)[:, None]
        acc = np.zeros_like(vc); np.add.at(acc, idx, vc[nbf]); vc = 0.5 * vc + 0.5 * acc / np.maximum(deg, 1)[:, None]
    return v, f, vc[f].mean(1)


def palette_fit(imgs, n, seed=0):
    """shared k-means palette over every opaque pixel of every view (one palette per subject)."""
    px = np.concatenate([im[..., :3][im[..., 3] > 0] for im in imgs]).astype(float)
    rng = np.random.default_rng(seed)
    C = px[rng.choice(len(px), min(n, len(px)), replace=False)]
    for _ in range(20):
        lab = ((px[:, None] - C[None]) ** 2).sum(-1).argmin(1)
        for k in range(len(C)):
            if (lab == k).any():
                C[k] = px[lab == k].mean(0)
    return C


def apply_palette(im, C):
    o = im.copy(); a = im[..., 3] > 0
    px = im[..., :3][a].astype(float)
    o[..., :3][a] = C[((px[:, None] - C[None]) ** 2).sum(-1).argmin(1)].astype(np.uint8)
    return o


def despeckle(im):
    """a pixel whose colour appears in none of its 8 neighbours takes the most common neighbour colour."""
    o = im.copy(); H, W = im.shape[:2]
    for y in range(1, H - 1):
        for x in range(1, W - 1):
            if im[y, x, 3] == 0:
                continue
            nb = im[y - 1:y + 2, x - 1:x + 2].reshape(-1, 4)
            nb = np.delete(nb, 4, 0)
            nb = nb[nb[:, 3] > 0]
            if len(nb) < 5 or (nb[:, :3] == im[y, x, :3]).all(1).any():
                continue
            keys, cnt = np.unique(nb[:, :3], axis=0, return_counts=True)
            o[y, x, :3] = keys[cnt.argmax()]
    return o


def camera(yaw_deg, elev_deg):
    y, e = math.radians(yaw_deg), math.radians(elev_deg)
    Ry = np.array([[math.cos(y), 0, math.sin(y)], [0, 1, 0], [-math.sin(y), 0, math.cos(y)]])
    Rx = np.array([[1, 0, 0], [0, math.cos(e), -math.sin(e)], [0, math.sin(e), math.cos(e)]])
    return Rx @ Ry


def raster(v, f, fc, R, size, scale):
    """returns rgb (size,size,3), alpha mask. camera looks down -z; x right, y up."""
    p = v @ R.T
    sx = (p[:, 0] * scale + size / 2)
    sy = (-p[:, 1] * scale + size / 2)
    z = p[:, 2]
    tri = f
    a, b, c = (np.stack([sx[tri[:, i]], sy[tri[:, i]]], 1) for i in range(3))
    n = np.cross(p[tri[:, 1]] - p[tri[:, 0]], p[tri[:, 2]] - p[tri[:, 0]])
    nl = np.linalg.norm(n, axis=1, keepdims=True) + 1e-12
    n = n / nl
    light = np.array([-0.45, 0.75, 0.5]); light /= np.linalg.norm(light)
    d = np.abs(n @ light)
    band = np.where(d > 0.55, 1.08, np.where(d > 0.25, 0.92, 0.74))
    col = fc * band[:, None]
    zb = np.full((size, size), -1e9); rgb = np.zeros((size, size, 3)); A = np.zeros((size, size), bool)
    zt = z[tri]
    for i in range(len(tri)):
        x0 = int(max(0, math.floor(min(a[i, 0], b[i, 0], c[i, 0]))))
        x1 = int(min(size - 1, math.ceil(max(a[i, 0], b[i, 0], c[i, 0]))))
        y0 = int(max(0, math.floor(min(a[i, 1], b[i, 1], c[i, 1]))))
        y1 = int(min(size - 1, math.ceil(max(a[i, 1], b[i, 1], c[i, 1]))))
        if x1 < x0 or y1 < y0:
            continue
        xs, ys = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
        den = (b[i, 1] - c[i, 1]) * (a[i, 0] - c[i, 0]) + (c[i, 0] - b[i, 0]) * (a[i, 1] - c[i, 1])
        if abs(den) < 1e-12:
            continue
        w0 = ((b[i, 1] - c[i, 1]) * (xs - c[i, 0]) + (c[i, 0] - b[i, 0]) * (ys - c[i, 1])) / den
        w1 = ((c[i, 1] - a[i, 1]) * (xs - c[i, 0]) + (a[i, 0] - c[i, 0]) * (ys - c[i, 1])) / den
        w2 = 1 - w0 - w1
        inside = (w0 >= -1e-6) & (w1 >= -1e-6) & (w2 >= -1e-6)
        if not inside.any():
            continue
        zz = w0 * zt[i, 0] + w1 * zt[i, 1] + w2 * zt[i, 2]
        sub = zb[y0:y1 + 1, x0:x1 + 1]
        upd = inside & (zz > sub)
        sub[upd] = zz[upd]
        rgb[y0:y1 + 1, x0:x1 + 1][upd] = col[i]
        A[y0:y1 + 1, x0:x1 + 1][upd] = True
    return np.clip(rgb, 0, 255).astype(np.uint8), A


def block_majority(rgb, A, k):
    H, W = A.shape[0] // k, A.shape[1] // k
    out = np.zeros((H, W, 3), np.uint8); oa = np.zeros((H, W), bool)
    for y in range(H):
        for x in range(W):
            m = A[y * k:(y + 1) * k, x * k:(x + 1) * k]
            if m.mean() >= 0.5:
                px = rgb[y * k:(y + 1) * k, x * k:(x + 1) * k][m]
                # majority colour (mode of quantized colours), not an average -> no blur
                q = (px // 8).astype(int)
                keys = q[:, 0] * 1024 + q[:, 1] * 32 + q[:, 2]
                vals, cnt = np.unique(keys, return_counts=True)
                out[y, x] = px[keys == vals[cnt.argmax()]][0]
                oa[y, x] = True
    return out, oa


def outline(rgb, A):
    pad = np.pad(A, 1)
    edge = A & ~(pad[:-2, 1:-1] & pad[2:, 1:-1] & pad[1:-1, :-2] & pad[1:-1, 2:])
    o = rgb.copy(); o[edge] = OUTLINE
    return np.dstack([o, A.astype(np.uint8) * 255])


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("mesh"); ap.add_argument("out")
    ap.add_argument("--h", type=int, default=48, help="sprite canvas size in native pixels")
    ap.add_argument("--elev", type=float, default=35)
    ap.add_argument("--up", default="y")
    ap.add_argument("--yaw0", type=float, default=0)
    ap.add_argument("--voxel", type=int, default=0)
    ap.add_argument("--dirs", default="all", help="all = 8 quarter + top; or comma list of yaw degrees")
    ap.add_argument("--smooth", type=int, default=0, help="laplacian smoothing iterations (AI meshes: 3-6)")
    ap.add_argument("--colors", type=int, default=0, help="shared k-means palette size (0 = off)")
    a = ap.parse_args()
    frames = load(a.mesh, a.up)
    frames = [smooth_frame(v, f, fc, a.smooth) for v, f, fc in frames]
    if a.voxel:
        frames = [voxelize(v, f, fc, a.voxel) for v, f, fc in frames]
    yaws = range(0, 360, 45) if a.dirs == "all" else [float(x) for x in a.dirs.split(",")]
    views = [(yaw, a.elev) for yaw in yaws] + ([(0, 90)] if a.dirs == "all" else [])
    sheets = {"native": [], "cleaned": []}
    for v, f, fc in frames:          # rows = animation frames, columns = directions
        rows = {"native": [], "cleaned": []}
        for yaw, el in views:
            R = camera(yaw + a.yaw0, el)
            size = a.h
            rgb, A = raster(v, f, fc, R, size, size * 0.46)
            rows["native"].append(np.dstack([rgb, A.astype(np.uint8) * 255]))
            rgb4, A4 = raster(v, f, fc, R, size * 4, size * 4 * 0.46)
            c, ca = block_majority(rgb4, A4, 4)
            rows["cleaned"].append(np.dstack([c, ca.astype(np.uint8) * 255]))
        for k in sheets:
            sheets[k].append(np.concatenate(rows[k], 1))
    for k, rows in sheets.items():
        sheet = np.concatenate(rows, 0)
        if a.colors:
            sheet = despeckle(apply_palette(sheet, palette_fit([sheet], a.colors)))
        sheet = outline(sheet[..., :3], sheet[..., 3] > 0)
        Image.fromarray(sheet, "RGBA").save(f"{a.out}-{k}.png")
        Image.fromarray(sheet, "RGBA").resize((sheet.shape[1] * 4, sheet.shape[0] * 4), Image.NEAREST).save(f"{a.out}-{k}-x4.png")
    print("ok", a.out, len(frames), "frame(s)", len(frames[0][1]), "faces")


if __name__ == "__main__":
    main()
