import v4,re,json
from v4 import *
# order matters: the slash must lie above title and garments
S=[("P1 jacket",dict()),("P2 haori",dict(sel=3,him="h_haori_collar_7.png",w="Feels like wind.")),("P3 crimson",dict(red=True,him="h_jacketred_sleeve_7.png",w="Even faster in red.")),("P4 expression",dict(poses=True)),("P5 to the sky",dict(poses=True,sel=3,him="h_pose_sky_3.png",w="To the top!")),("P6 yours",dict(slash=True,him="h_jacket_joy_5.png",w="",purse=1800)),("P7 worn",dict(buy="Worn",him="h_jacket_joy_7.png",w="Mine now!",purse=1800))]
open("v4.html","w").write(html("".join(D3(name=n,**k) for n,k in S)))
JS="""()=>[...document.querySelectorAll('.screen')].map(s=>{const seen={};return [s.id,[...s.children].map(c=>{let k=[...c.classList].find(q=>q.startsWith('i_'));if(k)k=k.slice(2).replace(/^h_.*/,'him').replace(/^(hang_[a-z]+?)(red)?_\\d$/,'$1').replace(/^(strip|linen)_/,'curtain_').replace(/^banner(_side)?$/,'banner').replace(/^c_(\\w+)_ink$/,'pose_$1');else if(c.textContent.trim())k='text '+c.textContent.trim().slice(0,24);else if(c.querySelector('.lame'))k='title';else if(c.querySelector('path[fill=\"#E84B3C\"]'))k='the stroke';else if(c.querySelector('svg'))k='drawing';else k='shade';seen[k]=(seen[k]||0)+1;return seen[k]>1?k+' '+seen[k]:k})]})"""
from playwright.sync_api import sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path="/usr/bin/google-chrome",args=["--no-sandbox"]);g=b.new_page();g.goto("file:///tmp/dz/v4/v4.html");N=g.evaluate(JS);b.close()
json.dump(N,open("names.json","w"));print([(a,len(l)) for a,l in N]);print(N[0][1])
v4.shots()
