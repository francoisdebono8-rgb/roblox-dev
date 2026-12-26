from playwright.sync_api import sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch();g=b.new_page(viewport=dict(width=1600,height=900));g.goto("file:///tmp/mon/b/doc.html");g.wait_for_timeout(800)
    bad=g.evaluate("()=>[...document.querySelectorAll('.p')].map((q,i)=>{let m=0;q.querySelectorAll('*').forEach(e=>{const r=e.getBoundingClientRect();if(!e.closest('.pg')&&!e.closest('.i img'))m=Math.max(m,r.bottom-q.getBoundingClientRect().top)});return [i+1,Math.round(m)]}).filter(x=>x[1]>888)");print("over",bad)
    g.pdf(path="doc.pdf",width="1600px",height="900px",print_background=True)
    for i,q in enumerate(g.query_selector_all(".p")): q.screenshot(path=f"p{i+1:02d}.png")
    b.close()
