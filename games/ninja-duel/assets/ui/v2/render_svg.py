import asyncio
src=open('build.py').read().split('# ---------- shared screen parts')[0]
ns={}; exec(src,ns)
A,Bp=ns['A'],ns['Bp']
W='#FFFFFF'
items={}
items['nd_emblem_blades']=(512,f'<svg width="512" height="512" viewBox="-120 -120 240 240"><g transform="rotate(-24)"><path d="{A}" fill="#fff"/><path d="{Bp}" fill="#fff"/></g></svg>')
items['nd_emblem_spark']=(512,'<svg width="512" height="512" viewBox="-120 -120 240 240"><g transform="rotate(-24)"><path d="M-92 0 L0 -3.2 L92 0 L0 3.2 Z" fill="#fff" opacity=".85"/><path d="M0 -52 L13 0 L0 52 L-13 0 Z" fill="#fff"/></g></svg>')
import re
for n in ['duels','missions','huit','boutique','carte','reglages','classement','menu','objectif']:
    svg=ns['ico'](n,128,'#FFFFFF','#FF00FF')
    # line layer: hide accent (magenta) ; accent layer: only magenta shapes as white
    line=svg.replace('fill="#FF00FF" stroke="none"','fill="none" stroke="none"').replace('stroke="#FF00FF"','stroke="none"')
    # reglages knobs filled #141011 -> keep as transparent hole: render them as erase? make them none
    line=line.replace('fill="#141011"','fill="none"')
    acc=svg.replace('stroke="#FFFFFF"','stroke="none"').replace('fill="#141011"','fill="none"').replace('#FF00FF','#FFFFFF')
    items[f'nd_icon_{n}']=(128,line); items[f'nd_icon_{n}_ck']=(128,acc)
from playwright.async_api import async_playwright
async def main():
  async with async_playwright() as p:
    b=await p.chromium.launch(executable_path='/usr/bin/google-chrome')
    for name,(sz,svg) in items.items():
      pg=await b.new_page(viewport={'width':sz,'height':sz})
      await pg.set_content(f'<html><body style="margin:0;background:transparent">{svg.replace("display:block;","")}</body></html>')
      await pg.screenshot(path=f'hd/{name}.png',omit_background=True,clip={'x':0,'y':0,'width':sz,'height':sz})
      await pg.close()
    await b.close()
asyncio.run(main())
print(len(items))
