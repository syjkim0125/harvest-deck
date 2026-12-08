"""Sample the reference picture at the centres of its own pseudo-pixel cells (fitted pitch/phase), and put a cell grid back."""
import numpy as np
from PIL import Image
REF = "/home/user/harvest-deck/docs/design-system/visuals/bg-direction/refs/ref3.png"
PX, OX, PY, OY = 5.545, 4.01, 5.695, 1.28
def cells(im):
    a = np.asarray(im.convert("RGB"))
    nx = int((a.shape[1]-OX)//PX); ny = int((a.shape[0]-OY)//PY)
    out = np.zeros((ny, nx, 3), np.uint8)
    for j in range(ny):
        y0 = int(round(OY+j*PY)); y1 = int(round(OY+(j+1)*PY))
        for i in range(nx):
            x0 = int(round(OX+i*PX)); x1 = int(round(OX+(i+1)*PX))
            blk = a[y0+1:y1-1, x0+1:x1-1].reshape(-1, 3)
            out[j, i] = np.median(blk, axis=0)
    return Image.fromarray(out)
def back(grid_im, ref_im, box=None):
    """Write grid cells (all, or those inside box in grid coords) back into a copy of the ref picture."""
    a = np.asarray(ref_im.convert("RGB")).copy(); g = np.asarray(grid_im.convert("RGB"))
    i0, j0, i1, j1 = box or (0, 0, g.shape[1], g.shape[0])
    for j in range(j0, j1):
        y0 = int(round(OY+j*PY)); y1 = int(round(OY+(j+1)*PY))
        for i in range(i0, i1):
            x0 = int(round(OX+i*PX)); x1 = int(round(OX+(i+1)*PX))
            a[y0:y1, x0:x1] = g[j, i]
    return Image.fromarray(a)
if __name__ == "__main__":
    g = cells(Image.open(REF)); g.save("ref3_cells.png"); print(g.size)
