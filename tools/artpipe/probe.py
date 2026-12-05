import sys, numpy as np
from PIL import Image
from scipy import ndimage as nd
D='/home/user/firefly-jars/art-gen/out/'
for ch in ['ch11','ch12','ch13','ch14']:
    O=np.array(Image.open(D+ch+'_open.png').convert('RGBA')).astype(float)
    a=O[:,:,3]
    low=a<60
    lab,n=nd.label(low)
    border=set(np.unique(np.concatenate([lab[0],lab[-1],lab[:,0],lab[:,-1]])))
    sizes=nd.sum(low,lab,range(1,n+1))
    cands=[(sizes[i-1],i) for i in range(1,n+1) if i not in border]
    cands.sort(reverse=True)
    print(ch, 'holes', [(int(s)) for s,i in cands[:4]])
    if cands:
        m=lab==cands[0][1]
        ys,xs=np.where(m); print('  interior x',xs.min(),xs.max(),'y',ys.min(),ys.max(),'cx',np.median(xs))
    ys,xs=np.where(a>40); print('  opaque bbox',xs.min(),xs.max(),ys.min(),ys.max())
