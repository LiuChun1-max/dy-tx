from PIL import Image,ImageDraw,ImageFilter,ImageChops
from pathlib import Path
from math import sin,cos,tau
from random import Random
root=Path(__file__).parent
out=root/'assets'; seq=out/'snow';seq.mkdir(exist_ok=True)
r=Random(73)
W,H=576,1024
moon=Image.new('RGBA',(W,H));d=ImageDraw.Draw(moon)
d.ellipse((69,108,183,222),'#fff0bc');d.ellipse((91,88,197,200),fill=(0,0,0,0))
def star(d,x,y,s):
    d.polygon([(x+cos(i*tau/8)*s*(.23 if i%2 else 1),y+sin(i*tau/8)*s*(.23 if i%2 else 1)*1.36) for i in range(8)],'#fff5cf')
for x,y,s in [(154,146,14),(191,190,6),(69,84,5),(460,224,10),(500,170,4),(86,760,7)]:star(d,x,y,s)
for i in range(95):
    x=r.randrange(W); y=r.randrange(320);s=r.choice([.5,1,1.5]);d.ellipse((x-s,y-s,x+s,y+s),(255,246,217,r.randrange(60,220)))
base=Image.new('RGBA',(W,H));d=ImageDraw.Draw(base)
for y in range(H):d.line((0,y,W,y),fill=(20,32,86,int(118*max(0,1-y/360,y/240-3.27)**2)))
for blur in (30,7):
    halo=Image.new('RGBA',base.size,'#ffcf85');halo.putalpha(moon.getchannel('A').filter(ImageFilter.GaussianBlur(blur)));base.alpha_composite(halo)
base.alpha_composite(moon);base.save(out/'moon.png',optimize=True)
# Each depth layer wraps by a whole tile over four seconds.
flakes=[(r.random()*W,r.random()*256,r.random()*tau,k) for k,n in [(1,22),(2,10),(3,3)] for _ in range(n)]
for f in range(48):
    frame=Image.new('RGBA',(W,H));t=f/48
    for k in range(1,4):
        layer=Image.new('L',(W,H));d=ImageDraw.Draw(layer)
        for x,y,p,z in flakes:
            if z!=k:continue
            a=x+sin(p+tau*t)*k*6;b=(y+t*k*256)%256;s=(1,2,5)[k-1];opacity=int(155+80*sin(p+tau*t))
            for j in range(-1,5):
                v=b+j*256;d.ellipse((a-s,v-s,a+s,v+s),opacity)
        color=Image.new('RGBA',(W,H),'#eefaff');color.putalpha(layer.filter(ImageFilter.GaussianBlur((.55,1,3.2)[k-1])));frame.alpha_composite(color)
    frame.save(seq/f'snow_{f:03}.png')
