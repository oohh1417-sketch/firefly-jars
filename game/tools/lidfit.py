# Warp the shell lid's wavy bottom edge so its waves follow the jar rim's waves (same phase).
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter1d, map_coordinates
A='/home/user/firefly-jars/game/art/reef/'
L=np.array(Image.open('/tmp/claude-0/art/reef/lid_orig.png').convert('RGBA')).astype(float)
J=np.array(Image.open(A+'jar_front.png').convert('RGBA'))[:,:,3]
H,W=L.shape[:2]; LW=0.84
def bottom(a,x):
    c=np.where(a[:,x]>60)[0]; return c.max() if len(c) else np.nan
def top(a,x):
    c=np.where(a[:60,x]>60)[0]; return c.min() if len(c) else np.nan
b=np.array([bottom(L[:,:,3],x) for x in range(W)])
xj=np.clip(np.round(160+(np.arange(W)-160)*LW).astype(int),0,319)
s=np.array([top(J,x) for x in range(320)])
s=np.where(np.isnan(s),np.nanmax(s),s); s=gaussian_filter1d(s,2)
sj=s[xj]
ctr=(np.arange(W)>90)&(np.arange(W)<230)
Bc=np.nanmean(b[ctr]); sc=np.mean(sj[ctr])
D=Bc-7+(sj-sc)/LW*0.9
d=D-b
win=np.clip(np.minimum(np.arange(W)-30, 290-np.arange(W))/30.0,0,1)   # ease off at the lid ends
d=gaussian_filter1d(np.nan_to_num(d),3)*win
y0=int(np.nanmin(b))-45
yy,xx=np.mgrid[0:H+12,0:W].astype(float)
wgt=np.clip((yy-y0)/(np.nanmax(b)-y0),0,1)
src=yy-d[None,:]*wgt
out=np.zeros((H+12,W,4))
for c in range(4):
    out[...,c]=map_coordinates(L[...,c],[src,xx],order=1,mode='constant',cval=0)
nb=[bottom(out[:,:,3],x) for x in range(0,W,16)]
print('new bottom',[int(v) if not np.isnan(v) else -1 for v in nb]); print('target',[int(v) for v in D[::16]])
Image.fromarray(np.clip(out,0,255).astype('uint8')[:H]).save(A+'lid.png')
