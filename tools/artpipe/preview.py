import sys
from PIL import Image, ImageDraw, ImageFont, ImageChops
D='/home/user/firefly-jars/art-gen/out/'
ch, title, closed = sys.argv[1], sys.argv[2], sys.argv[3]
out = sys.argv[4]
F='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
def font(s): return ImageFont.truetype(F,s)
def L(n): return Image.open(D+n+'.png').convert('RGBA')
def crop(im): return im.crop(im.getchannel("A").point(lambda a: 255 if a>40 else 0).getbbox())
def fit(im,w,h):
    im=crop(im); im.thumbnail((w,h),Image.LANCZOS); return im
def tint(im,c):
    t=Image.new('RGBA',im.size,c+(255,)); r=ImageChops.multiply(im,t); r.putalpha(im.getchannel('A')); return r
COL=[(255,214,64),(70,210,235),(255,120,180),(150,220,70),(180,150,240),(255,150,50),(70,120,240),(255,255,255),(235,70,70),(110,230,190)]
W,H=2400,2700
c=Image.new('RGBA',(W,H),(250,243,228,255)); d=ImageDraw.Draw(c)
d.text((60,40),title,font=font(80),fill=(70,50,30))
d.text((60,140),"Made by the image robot. Not in the game yet. Waiting for your OK.",font=font(36),fill=(120,100,80))
# mock level
bg=Image.open(D+ch+'_bg.png').convert('RGBA').resize((900,1350))
scene=bg.copy()
shelf=crop(L(ch+'_shelf')); shelf=shelf.resize((880,int(shelf.size[1]*880/shelf.size[0])))
jo=crop(L(ch+'_open')); item=crop(L(ch+'_item'))
jw=165; jo=jo.resize((jw,int(jo.size[1]*jw/jo.size[0])))
sy=1050
scene.alpha_composite(shelf,(10,sy-int(shelf.size[1]*0.45)))
for k in range(4):
    x=50+k*205; y=sy-jo.size[1]+12
    j=jo.copy(); scene.alpha_composite(j,(x,y))
    iw=int(jw*0.36)
    for n in range(4):
        it=tint(item.resize((iw,int(item.size[1]*iw/item.size[0]))),COL[(k*2+n*3+(k>1))%10])
        scene.alpha_composite(it,(x+(jw-iw)//2, y+int(jo.size[1]*0.745)-(n+1)*int(iw*1.02)))
c.alpha_composite(scene,(60,230)); d.text((60,1590),"How a level could look",font=font(34),fill=(70,50,30))
# jar set
x=1010
for n,lab in [(closed,'Closed'),(ch+'_open','Open'),(ch+'_lid','Lid'),(ch+'_cracked','Cracked'),(ch+'_ribbon','Ribbon')]:
    try: im=L(n)
    except Exception: continue
    if lab=='Closed':
        im=crop(im); sc=min(250/im.size[0],620/im.size[1]); im=im.resize((int(im.size[0]*sc),int(im.size[1]*sc)))
    elif lab=='Lid':
        im=crop(im); im=im.resize((int(im.size[0]*sc),int(im.size[1]*sc)))
    else: im=fit(im,250,620)
    c.alpha_composite(im,(x+(270-im.size[0])//2,260+(620-im.size[1])//2)); d.text((x+60,900),lab,font=font(32),fill=(70,50,30)); x+=275
# items tinted
it=fit(L(ch+'_item'),120,120)
for k,col in enumerate(COL):
    c.alpha_composite(tint(it,col),(1010+(k%5)*135,980+(k//5)*140))
d.text((1010,1270),"Item in the 10 game colors",font=font(32),fill=(70,50,30))
hp=fit(L(ch+'_helper'),1330,380); c.alpha_composite(hp,(1010,1330)); d.text((1010,1720),"Helper (4 poses)",font=font(32),fill=(70,50,30))
ui=fit(L(ch+'_ui'),1100,740); c.alpha_composite(ui,(60,1800)); d.text((60,2560),"Buttons and panel",font=font(32),fill=(70,50,30))
pt=fit(L(ch+'_parts'),1100,320); c.alpha_composite(pt,(1250,1800)); d.text((1250,2130),"Moving parts",font=font(32),fill=(70,50,30))
sh=fit(L(ch+'_shelf'),1100,250); c.alpha_composite(sh,(1250,2200)); d.text((1250,2460),"Shelf",font=font(32),fill=(70,50,30))
c.convert('RGB').save(out,quality=90)
