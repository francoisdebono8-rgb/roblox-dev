"""series_board.py SPEC.json OUT.jpg : the shooting board of a clip of the series (French captions; CM, 19/12)."""
import json,sys,subprocess,os,textwrap
from PIL import Image,ImageDraw,ImageFont
spec=json.load(open(sys.argv[1])); out=sys.argv[2]
F='/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'; FB='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
f_t=ImageFont.truetype(FB,34); f_s=ImageFont.truetype(F,19); f_h=ImageFont.truetype(FB,21); f_c=ImageFont.truetype(F,17); f_n=ImageFont.truetype(F,18)
W,H=300,533; pad=16; cap=230
panels=spec['panels']; n=len(panels)
cols=spec.get('cols',n); rows=(n+cols-1)//cols
head=110; foot=40+26*len(spec.get('notes',[]))
sheet=Image.new('RGB',(pad+cols*(W+pad),head+rows*(H+cap+pad)+foot),(18,18,22))
d=ImageDraw.Draw(sheet)
d.text((pad,18),spec['title'],font=f_t,fill=(255,236,170))
d.text((pad,64),spec.get('subtitle',''),font=f_s,fill=(200,200,210))
def wrap(t,font,width):
    lines=[]
    for para in t.split('\n'):
        words=para.split(); cur=''
        for w in words:
            tt=(cur+' '+w).strip()
            if d.textlength(tt,font=font)<=width: cur=tt
            else: lines.append(cur); cur=w
        lines.append(cur)
    return lines
for k,p in enumerate(panels):
    c,r=k%cols,k//cols; x=pad+c*(W+pad); y=head+r*(H+cap+pad)
    if p.get('src'):
        tmp='/tmp/board_frame.jpg'
        subprocess.run(['ffmpeg','-v','error','-y','-ss',str(p['t']),'-i',p['src'],'-frames:v','1','-vf',f'scale={W}:{H}:force_original_aspect_ratio=increase,crop={W}:{H}',tmp],check=True)
        im=Image.open(tmp)
    else:
        im=Image.new('RGB',(W,H),(52,52,60)); dd=ImageDraw.Draw(im)
        yy=H//2-60
        for line in wrap(p.get('placeholder','à tourner'),f_h,W-30):
            dd.text((15,yy),line,font=f_h,fill=(235,235,240)); yy+=28
    sheet.paste(im,(x,y))
    if p.get('overlay'):
        d.rectangle([x,y,x+W,y+30],fill=(0,0,0))
        d.text((x+8,y+5),p['overlay'],font=f_c,fill=(255,214,120))
    d.rectangle([x,y,x+W-1,y+H-1],outline=(90,90,100))
    yy=y+H+8
    d.text((x,yy),p['name'],font=f_h,fill=(255,236,170)); yy+=28
    d.text((x,yy),p['time'],font=f_n,fill=(170,200,255)); yy+=26
    for line in wrap(p['what'],f_c,W): d.text((x,yy),line,font=f_c,fill=(235,235,240)); yy+=21
    yy+=4
    for line in wrap('Caméra : '+p['cam'],f_c,W): d.text((x,yy),line,font=f_c,fill=(160,160,175)); yy+=21
yy=head+rows*(H+cap+pad)+6
for note in spec.get('notes',[]):
    d.text((pad,yy),'• '+note,font=f_n,fill=(215,215,225)); yy+=26
sheet.save(out,quality=88)
print(out,sheet.size)
