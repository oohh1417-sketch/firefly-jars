"""Cut one AI-generated chapter set (art-gen/out/chNN_*.png) into the game's painted-world files.
usage: prep.py ch11 treetop
Writes game/art/<world>/ and prints the PAINT settings for regions_more.gd."""
import sys, json, numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage as nd

SRC = '/home/user/firefly-jars/art-gen/out/'
GAME = '/home/user/firefly-jars/game/art/'
ART_W = 448          # jar art width (wider than the old 320 for sharper glass)
PMAX = 0.3           # decorations may reach this far (per jar width) past each side of the jar
ch, world = sys.argv[1], sys.argv[2]
OUT = GAME + world + '/'
import os; os.makedirs(OUT, exist_ok=True)

SUF = os.environ.get('SUFFIX', '')   # '_r': the 2026-12-04 redo pieces (chNN_open_r.png ...)
def load(n):
    return np.array(Image.open(SRC + ch + '_' + n + SUF + '.png').convert('RGBA')).astype(np.float32)

def interior(A, close=0):
    a = A[:, :, 3]
    low = a < 60
    if close:   # seal small gaps in the glass outline (e.g. where a rope ladder hooks over the rim)
        low = ~nd.binary_closing(~low, iterations=close)
    lab, n = nd.label(low)
    border = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]])))
    sizes = nd.sum(low, lab, range(1, n + 1))
    best = max((sizes[i - 1], i) for i in range(1, n + 1) if i not in border)[1]
    m = lab == best
    ys, xs = np.where(m)
    x0, x1, y0 = xs.min(), xs.max(), ys.min()
    # the rim opening above the main hole (a separate hole inside the glass's x range)
    for i in range(1, n + 1):
        if i in border or i == best:
            continue
        yy, xx = np.where(lab == i)
        if len(yy) > 400 and xx.min() >= x0 - 30 and xx.max() <= x1 + 30 and yy.max() <= y0 + 40:
            m |= lab == i
    return m

def warp(A, s, dx, dy, shape):
    """A scaled by s about the origin, then moved by (dx, dy), on a canvas of shape."""
    im = Image.fromarray(A.clip(0, 255).astype(np.uint8), 'RGBA')
    W, H = int(round(im.width * s)), int(round(im.height * s))
    im = im.resize((W, H), Image.LANCZOS)
    c = Image.new('RGBA', (shape[1], shape[0]), (0, 0, 0, 0))
    c.paste(im, (int(round(dx)), int(round(dy))))
    return np.array(c).astype(np.float32)

def register(Mv, Fx, rows, s0=1.0, dx0=0.0, dy0=0.0, srange=0.12, trange=60):
    """Scale + shift that lays moving image Mv over fixed image Fx, matching alpha masks in rows (a slice of Fx rows)."""
    k = 4   # work at quarter size
    fm = (Fx[::k, ::k, 3] > 128)
    r0, r1 = rows.start // k, rows.stop // k
    best = (-1, s0, dx0, dy0)
    mv = Image.fromarray((Mv[:, :, 3] > 128).astype(np.uint8) * 255)
    def score(s, dx, dy):
        W, H = int(Mv.shape[1] * s / k), int(Mv.shape[0] * s / k)
        im = mv.resize((max(1, W), max(1, H)), Image.BILINEAR)
        c = Image.new('L', (fm.shape[1], fm.shape[0]), 0)
        c.paste(im, (int(round(dx / k)), int(round(dy / k))))
        m = np.array(c) > 128
        a, b = m[r0:r1], fm[r0:r1]
        return (a & b).sum() / max(1, (a | b).sum())
    for it, (ss, ts) in enumerate([(srange, trange), (srange / 4, trange / 4), (srange / 16, trange / 12)]):
        s_c, dx_c, dy_c = best[1], best[2], best[3]
        for s in np.linspace(s_c - ss, s_c + ss, 9):
            for dx in np.linspace(dx_c - ts, dx_c + ts, 9):
                for dy in np.linspace(dy_c - ts, dy_c + ts, 9):
                    sc = score(s, dx, dy)
                    if sc > best[0]:
                        best = (sc, s, dx, dy)
    return best

O = load('open')
H, W = O.shape[:2]
inner = interior(O)
for cl in (4, 8, 14):   # the glass is far wider than the hole found: the inside leaked out through a gap
    if inner.any(axis=0).sum() > 0.25 * (np.ptp(np.where(O[:, :, 3].max(0) > 100)[0]) + 1):
        break
    inner = interior(O, cl)
ys, xs = np.where(inner)
iy0, iy1 = ys.min(), ys.max()
ix0, ix1 = xs.min(), xs.max()
cx = (ix0 + ix1) / 2.0
glass_w = (ix1 - ix0) + 24
CUT = int(sys.argv[3]) if len(sys.argv) > 3 else 0
if CUT:
    O[CUT:] = 0
oy, ox = np.where(O[:, :, 3] > 100)
top, bot = oy.min(), oy.max()
left_span, right_span = cx - ox.min(), ox.max() - cx
unit = max(glass_w / 0.92, left_span / (0.5 + PMAX), right_span / (0.5 + PMAX))
pl = min(PMAX, max(0.0, left_span / unit - 0.5)) + 0.01
pr = min(PMAX, max(0.0, right_span / unit - 0.5)) + 0.01
x_l, x_r = cx - unit * (0.5 + pl), cx + unit * (0.5 + pr)
sc = ART_W / (x_r - x_l)          # source px -> art px
print('glass/unit', round(glass_w / unit, 3), 'pad', round(pl, 3), round(pr, 3), 'unit', round(unit))

def crop(A, y0=None, y1=None, yoff=0):
    """The jar art frame: columns x_l..x_r, rows top..bot (or y0..y1) of a picture in the open jar's frame, to ART_W wide."""
    y0 = top if y0 is None else y0
    y1 = bot + 1 if y1 is None else y1
    im = Image.fromarray(A.clip(0, 255).astype(np.uint8), 'RGBA')
    pad = Image.new('RGBA', (W + 2000, H + 2000), (0, 0, 0, 0))
    pad.paste(im, (1000, 1000))
    box = (int(round(x_l)) + 1000, int(y0) + yoff + 1000, int(round(x_r)) + 1000, int(y1) + yoff + 1000)
    c = pad.crop(box)
    return c.resize((ART_W, max(1, int(round((y1 - y0) * sc)))), Image.LANCZOS)

front = crop(O)
front.save(OUT + 'jar_front.png')
AH = front.height
# glass masks
fill = nd.binary_fill_holes(nd.binary_dilation(inner, iterations=12))
fill_img = np.zeros_like(O); fill_img[..., :3] = 255; fill_img[..., 3] = fill * 248
fi = crop(fill_img); fi.save(OUT + 'jar_fill.png')
fa = np.array(fi)[:, :, 3] > 128
back = np.zeros((AH, ART_W, 4), np.uint8); back[fa] = (200, 230, 240, 30)
Image.fromarray(back).save(OUT + 'jar_back.png')
edge = fa & ~nd.binary_erosion(fa, iterations=6)
e = np.zeros((AH, ART_W, 4), np.uint8); e[edge] = (255, 255, 255, 140)
Image.fromarray(e).filter(ImageFilter.GaussianBlur(0.8)).save(OUT + 'jar_edge.png')
# decorations in front of the things inside: colorful, solid pixels (not the bluish glass)
fr = np.array(front).astype(np.float32)
mx, mn = fr[..., :3].max(-1), fr[..., :3].min(-1)
sat = (mx - mn) / np.maximum(mx, 1)
deco = (fr[..., 3] > 150) & (sat > 0.25) & ~((fr[..., 2] > fr[..., 0]) & (sat < 0.4))
deco = nd.binary_opening(deco, iterations=1)
deco = nd.binary_dilation(deco, iterations=1) & (fr[..., 3] > 60)
d = fr.copy(); d[~deco, 3] = 0
Image.fromarray(d.astype(np.uint8)).save(OUT + 'jar_deco.png')

def from_open(name, rows):
    M = load(name)
    b = register(M, O, rows)
    print(name, 'iou', round(b[0], 3), 's', round(b[1], 3), 'dx', round(b[2]), 'dy', round(b[3]))
    return warp(M, b[1], b[2], b[3], O.shape), b

# cracked: the open jar with cracks, laid over the open jar
K, _ = from_open('cracked', slice(top, bot))
crop(K).save(OUT + 'jar_cracked.png')
# ribbon: only the white ribbon pixels that are new compared with the open jar
B, _ = from_open('ribbon', slice(top, bot))
lum = B[..., :3].mean(-1); sat = B[..., :3].max(-1) - B[..., :3].min(-1)
dd = np.abs(B - O).sum(-1)
m = (dd > 90) & (lum > 150) & (sat < 60) & (B[..., 3] > 150)
m = nd.binary_opening(m, iterations=2)
lab, n = nd.label(m)
sizes = nd.sum(m, lab, range(1, n + 1))
big = lab == (int(np.argmax(sizes)) + 1)
ry, rx = np.where(big)
band = np.zeros_like(big); band[ry.min() - 4:ry.max() + 5, ix0 - 30:ix1 + 30] = True
rib = big | (band & (dd > 45) & (lum > 165) & (sat < 50) & (B[..., 3] > 150))
rib = nd.binary_closing(rib, iterations=2) & (B[..., 3] > 100)
rb = B.copy(); rb[~rib, 3] = 0
rb[..., :3] = np.clip(rb[..., :3] + 20, 0, 255)
crop(rb).save(OUT + 'ribbon_front.png')
print('ribbon rows (src)', ry.min(), ry.max())
# closed jar: register by everything below the lid (the glass and the base)
C = load('closed')
try:
    ci = interior(C)
except ValueError:   # milky glass in the closed picture: use the open jar's glass (same canvas)
    ci = inner
cys, cxs = np.where(ci)
s0 = (ix1 - ix0) / max(1, cxs.max() - cxs.min())
dx0 = cx - s0 * (cxs.min() + cxs.max()) / 2
cb = np.where(C[:, :, 3] > 100)[0].max()
dy0 = bot - s0 * cb
best = register(C, O, slice(iy0 + 60, bot), s0, dx0, dy0, srange=0.15, trange=80)
best1 = register(C, O, slice(iy0 + 60, bot), 1.0, 0.0, 0.0, srange=0.05, trange=40)   # the edit usually keeps the canvas
if best1[0] > best[0]:
    best = best1
print('closed iou', round(best[0], 3), 's', round(best[1], 3))
Cw = warp(C, best[1], best[2], best[3] + 600, (H + 600, W, 4))   # 600 rows of headroom for a tall lid
cyl = np.where(Cw[:, :, 3] > 60)[0].min() - 600
ROWS = 150
y_end = top + ROWS / sc
cl = crop(Cw, cyl - 2, y_end, yoff=600)
closed_rows = cl.height
cl.save(OUT + 'jar_closed.png')
print('closed picture', cl.size, 'overlap rows', ROWS)

# the lid alone: the closed jar's pixels above the open jar's rim, plus the lid picture to check
L = load('lid')
la = L[:, :, 3] > 100
ca = C[:, :, 3] > 100
inside = (la & ca).sum() / max(1, la.sum())
print('lid inside closed', round(inside, 3))
if inside > 0.85:
    Lw = warp(L, best[1], best[2], best[3] + 600, (H + 600, W, 4))
else:
    Cs = C.copy()
    mxc, mnc = C[..., :3].max(-1), C[..., :3].min(-1)
    Cs[..., 3] = np.where(((mxc - mnc) / np.maximum(mxc, 1) > 0.25) & (C[..., 3] > 150), 255, 0)
    lb = register(L, Cs, slice(0, int(np.where(C[:, :, 3] > 60)[0].min() + 0.3 * C.shape[0])), 1.0, 0, 0, srange=0.25, trange=120)
    print('lid registered to closed', round(lb[0], 3))
    L2 = warp(L, lb[1], lb[2], lb[3], C.shape)
    Lw = warp(L2, best[1], best[2], best[3] + 600, (H + 600, W, 4))
la = Lw[:, :, 3] > 40
lys, lxs = np.where(la)
lid = Image.fromarray(Lw.clip(0, 255).astype(np.uint8)).crop((lxs.min(), lys.min(), lxs.max() + 1, lys.max() + 1))
lid_w_src = lxs.max() + 1 - lxs.min()
lid_bottom_src = lys.max() - 600          # in the open frame
lid = lid.resize((240, int(round(lid.height * 240 / lid.width))), Image.LANCZOS)
lid.save(OUT + 'lid.png')
# the decoration layer is drawn in front of the things inside, and so in front of a locked jar's lid too:
# leave out whatever the lid covers (as on the closed jar, where the lid hides the rim and the glass under it)
under = nd.binary_erosion(Lw[600:, :, 3] > 40, iterations=2)
Om = O.copy(); Om[..., 3] = np.where(under, 0, 255)
keep = np.array(crop(Om))[:, :, 3] > 128
d[~keep, 3] = 0
Image.fromarray(d.astype(np.uint8)).save(OUT + 'jar_deco.png')
print('deco pixels under the lid removed', int((~keep & (np.array(Image.open(OUT + 'jar_deco.png'))[..., 3] >= 0)).sum()))
lid_w = lid_w_src / unit
y_lb = (lid_bottom_src - top) / unit       # per jar width, below the art's top row
seat = (y_lb - 0.1) / lid_w
lid_cx = ((lxs.min() + lxs.max()) / 2 - cx) / unit

floor = (bot - iy1) / unit + 0.04
ceil = (iy0 - top) / unit + 0.12
ceil = max(ceil, y_lb + 0.12)   # the top thing sits clearly below the landed lid (Hatem)
tfrac = min(0.45, max(((iy0 - top) + 30) / (bot - top), (ry.max() - top + 12) / (bot - top), (ROWS / sc + 10) / (bot - top)))
bfrac = min(0.45, ((bot - iy1) + 30) / (bot - top))
P = {"top": round(tfrac, 3), "bot": round(bfrac, 3), "rim": False, "lid_w": round(lid_w, 4), "seat": round(seat, 4), "closed": ROWS,
     "flag": False, "floor": round(floor, 3), "ceil": round(ceil, 3), "deco": False, "glass": 1.6,
     "ribbon": [0, 0, 320, round(AH * 320 / ART_W, 1)], "fly": [1], "pad": [round(pl, 4), round(pr, 4)]}
print('lid center offset (jar widths)', round(lid_cx, 3))
print('PAINT', json.dumps(P))
json.dump(P, open('/home/user/firefly-jars/art-gen/' + world + '_paint.json', 'w'))
