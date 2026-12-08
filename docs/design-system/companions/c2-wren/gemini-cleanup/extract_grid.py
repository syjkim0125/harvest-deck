"""Step 1 of Gemini-source cleanup: recover the intended pixel grid from an upscaled AI image.
Finds the block size/offset that best explains the image, takes the median colour of each block's
centre, flood-fills background from the border, and writes an indexed native grid for HAND cleanup.
This output is a cleanup starting point, not an approved sprite.
usage: python extract_grid.py SRC.png OUT_PREFIX [block]
"""
import json
import sys

import numpy as np
from PIL import Image


def main(src, out, block="32"):
    P = float(block)
    a = np.asarray(Image.open(src).convert("RGB")).astype(int)
    H, W = a.shape[:2]
    best = None
    for ox in np.arange(0, P, 2):
        for oy in np.arange(0, P, 2):
            xs = np.arange(ox + P / 2, W, P).astype(int)
            ys = np.arange(oy + P / 2, H, P).astype(int)
            s = a[np.ix_(ys[::3], xs[::3])]
            xn = np.clip(xs[::3] + int(P / 4), 0, W - 1)
            e = np.abs(a[np.ix_(ys[::3], xn)] - s).sum()
            if best is None or e < best[0]:
                best = (e, ox, oy)
    _, ox, oy = best
    nx, ny = int((W - ox) // P), int((H - oy) // P)
    q = int(P * 0.3)
    grid = np.zeros((ny, nx, 3), int)
    for j in range(ny):
        for i in range(nx):
            cx, cy = int(ox + i * P + P / 2), int(oy + j * P + P / 2)
            grid[j, i] = np.median(a[cy - q:cy + q, cx - q:cx + q].reshape(-1, 3), 0)
    border = np.concatenate([grid[0], grid[-1], grid[:, 0], grid[:, -1]])
    bg = np.median(border, 0)
    near = np.abs(grid - bg).sum(2) < 60
    lum = grid.mean(2)
    seen = np.zeros_like(near)
    stack = [(j, i) for j in range(ny) for i in (0, nx - 1)] + [(j, i) for i in range(nx) for j in (0, ny - 1)]
    while stack:
        j, i = stack.pop()
        if not (0 <= j < ny and 0 <= i < nx) or seen[j, i] or not (near[j, i] or lum[j, i] > 235):
            continue
        seen[j, i] = True
        stack += [(j + 1, i), (j - 1, i), (j, i + 1), (j, i - 1)]
    alpha = ~seen
    ys, xs = np.where(alpha)
    y0, y1, x0, x1 = ys.min(), ys.max(), xs.min(), xs.max()
    img = np.zeros((ny, nx, 4), np.uint8)
    img[..., :3] = grid
    img[..., 3] = alpha * 255
    Image.fromarray(img[y0:y1 + 1, x0:x1 + 1]).save(out + "-raw.png")
    json.dump({"block": P, "offset": [float(ox), float(oy)], "grid": [nx, ny], "bg": bg.tolist(),
               "crop": [int(x0), int(y0), int(x1), int(y1)]}, open(out + "-raw.json", "w"))
    print("offset", ox, oy, "grid", nx, ny, "char bbox", x0, y0, x1, y1, "size", x1 - x0 + 1, y1 - y0 + 1)


if __name__ == "__main__":
    main(*sys.argv[1:])
