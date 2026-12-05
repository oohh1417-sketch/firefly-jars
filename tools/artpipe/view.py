import sys, json
from PIL import Image
w=sys.argv[1]; D=f'/home/user/firefly-jars/game/art/{w}/'
P=json.load(open(f'/home/user/firefly-jars/art-gen/{w}_paint.json'))
L=lambda n: Image.open(D+n+'.png').convert('RGBA')
f=L('jar_front'); AH=f.height
C=Image.new('RGBA',(448*6+60, AH+400),(150,160,170,255))
def put(im,x,y): C.alpha_composite(im,(x,y))
put(f,0,300)
cl=L('jar_closed'); g=f.copy(); put(g,460,300); put(cl,460,300+150-cl.height)
put(L('jar_cracked'),920,300)
put(f,1380,300); put(L('ribbon_front'),1380,300)
put(L('jar_deco'),1840,300)
# lid placed like the game: lid bottom at top + (0.1 + lid_w*seat)*unit_px, centered on glass
unit=448/(1+P['pad'][0]+P['pad'][1]); cxp=unit*(0.5+P['pad'][0])
lid=L('lid'); lw=P['lid_w']*unit; lh=lw*lid.height/lid.width; lid=lid.resize((int(lw),int(lh)))
yb=0.1*unit+lw*P['seat']
put(f,2300,300); put(lid,int(2300+cxp-lw/2),int(300+yb-lh))
C.thumbnail((2400,1200)); C.convert('RGB').save('/tmp/claude-0/sp/view_'+w+'.jpg')
