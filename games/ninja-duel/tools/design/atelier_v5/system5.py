# Every element of the V4/V5 graphic system as its own file: docs/design/systeme/ (SVG), and system.json for Figma.
import sys;sys.argv=sys.argv[:1];sys.path.insert(0,"/tmp/dz/v5")
from ink_shapes import *
import json,os
O="/home/claude/roblox-dev/games/ninja-duel/docs/design/systeme/"
J={"icons":{},"glyphs":{},"marks":{}}
def w(p,s): os.makedirs(os.path.dirname(O+p),exist_ok=True);open(O+p,"w").write(s)
for k in I:
    if k in("outfit",): continue
    d=EXTRA.get(k) or path(icon(k),1,0,0,2);J["icons"][k]=d
    w(f"icones/{k}.svg",f'<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"><path fill="#17181C" fill-rule="evenodd" d="{d}"/></svg>\n')
NAME={"!":"exclamation","?":"interrogation","'":"apostrophe","-":"tiret",".":"point",",":"virgule"}
for g,(s,a) in F.items():
    d=path(s,2,2,4);J["glyphs"][g]=[d,round(a*2+4,1)]
    w(f"lame/{NAME.get(g,g)}.svg",f'<svg xmlns="http://www.w3.org/2000/svg" width="{a*2+4:.1f}" height="38" viewBox="0 0 {a*2+4:.1f} 38"><path fill="#17181C" fill-rule="evenodd" d="{d}"/></svg>\n')
for n,(L,h,sd,dry) in {"trait-bouton":(300,56,2,.32),"trait-ligne":(120,10,1,.32)}.items():
    d=path(trait(L,h,sd,dry),1);J["marks"][n]=[d,L,h];w(f"marques/{n}.svg",f'<svg xmlns="http://www.w3.org/2000/svg" width="{L}" height="{h}" viewBox="0 0 {L} {h}"><path fill="#E84B3C" fill-rule="evenodd" d="{d}"/></svg>\n')
w("marques/embleme.svg",mark(120)+"\n");J["marks"]["embleme"]=mark(120)
d=path(porte(420,300,.05,.03,16),1);J["marks"]["porte"]=[d,420,300];w("marques/porte.svg",f'<svg xmlns="http://www.w3.org/2000/svg" width="420" height="300" viewBox="0 0 420 300"><path fill="#F7F7F5" d="{d}"/></svg>\n')
for t in ("TRACK JACKET","HIGH COLLAR","NINJA DUEL","SUMMONING SCROLL","NICE GUY","VICTORY","K.O."):
    s,W_,H_=title(t,84);J["marks"]["mot "+t]=s;w("lame/exemples/"+t.lower().replace(" ","-").replace(".","")+".svg",s+"\n")
json.dump(J,open("/tmp/dz/lib/system.json","w"));print(len(J["icons"]),list(J["icons"]),len(J["glyphs"]),os.path.getsize("/tmp/dz/lib/system.json"))
