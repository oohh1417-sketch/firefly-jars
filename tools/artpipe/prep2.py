import sys, os, shutil, numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage as nd
SRC='/home/user/firefly-jars/art-gen/out/'; GAME='/home/user/firefly-jars/game/art/'
ch, world = sys.argv[1], sys.argv[2]
parts = sys.argv[3].split(',')
OUT=GAME+world+'/'; os.makedirs(OUT, exist_ok=True)
def L(n): return Image.open(SRC+ch+'_'+n+'.png').convert('RGBA')
def tight(im, thr=20):
    a=np.array(im)[:,:,3]; ys,xs=np.where(a>thr); return im.crop((xs.min(),ys.min(),xs.max()+1,ys.max()+1))
def comps(im, n, thr=40, gap_merge=25):
    a=np.array(im)[:,:,3]>thr
    a2=nd.binary_dilation(a, iterations=gap_merge)
    lab,k=nd.label(a2); sizes=nd.sum(a,lab,range(1,k+1))
    order=np.argsort(sizes)[::-1][:n]
    out=[]
    for i in order:
        m=(lab==i+1)&(np.array(im)[:,:,3]>0)
        ys,xs=np.where(m)
        arr=np.array(im).copy(); arr[~m,3]=0
        out.append((xs.min(),ys.min(),Image.fromarray(arr).crop((xs.min(),ys.min(),xs.max()+1,ys.max()+1))))
    return out
# item
it=tight(L('item')); it=it.resize((300,int(round(it.height*300/it.width))),Image.LANCZOS); it.save(OUT+'item.png')
Image.new('RGBA',it.size,(0,0,0,0)).save(OUT+'item_eye.png'); print('item',it.size)
# helper poses: sheet order leap, landing, patch, cheer -> pose_1, pose_4, pose_2, pose_3
H_=L('helper'); ha=np.array(H_)[:,:,3]>40
prof=nd.uniform_filter1d(ha.sum(0).astype(float),15)
xs_=np.where(prof>0)[0]; x0_,x1_=xs_.min(),xs_.max(); span=x1_-x0_
cuts=[]
for k in (1,2,3):
    c0=int(x0_+span*k/4); lo,hi=c0-int(span*0.09),c0+int(span*0.09)
    cuts.append(lo+int(np.argmin(prof[lo:hi])))
bounds=[0]+cuts+[ha.shape[1]]
ps=[]
for i in range(4):
    arr=np.array(H_).copy(); arr[:,:bounds[i],3]=0; arr[:,bounds[i+1]:,3]=0
    im=Image.fromarray(arr); ps.append((bounds[i],0,tight(im,30)))
print('cuts',cuts,[round(prof[c]) for c in cuts])
hmax=max(p[2].height for p in ps); s=330/hmax
for (x,y,p),name in zip(ps,['pose_1','pose_4','pose_2','pose_3']):
    p=p.resize((int(p.width*s),int(p.height*s)),Image.LANCZOS)
    c=Image.new('RGBA',(p.width,330),(0,0,0,0)); c.paste(p,(0,330-p.height)); c.save(OUT+name+'.png'); print(name,c.size)
# shelf
sh=tight(L('shelf')); sh=sh.resize((1100,int(round(sh.height*1100/sh.width))),Image.LANCZOS); sh.save(OUT+'shelf.png')
a=np.array(sh)[:,:,3]>128; mid=a[:,440:660]; rows=np.where(mid.mean(1)>0.6)[0]
print('shelf',sh.size,'mid rows',rows.min(),rows.max())
shutil.copy(GAME+'grove/shadow.png',OUT+'shadow.png')
# background
Image.open(SRC+ch+'_bg.png').convert('RGB').save(OUT+'bg.jpg',quality=90)
# moving parts
pp=sorted(comps(L('parts'),3,gap_merge=10),key=lambda c:c[0])
for (x,y,p),name in zip(pp,parts):
    p.thumbnail((300,300),Image.LANCZOS); p.save(OUT+name+'.png'); print(name,p.size)
# UI kit
UI=GAME+'ui/'+world+'/'; os.makedirs(UI,exist_ok=True)
cs=comps(L('ui'),4,gap_merge=3)
cs=sorted(cs,key=lambda c:c[2].width*c[2].height,reverse=True)
panel=cs[0]; rest=cs[1:]
rnd=min(rest,key=lambda c:abs(c[2].width/c[2].height-1)); rest=[c for c in rest if c is not rnd]
btn=min(rest,key=lambda c:c[1]); pill=[c for c in rest if c is not btn][0]
for c,n in [(panel,'panel'),(btn,'btn'),(rnd,'round'),(pill,'pill')]:
    c[2].save(UI+n+'.png'); print('ui',n,c[2].size)
