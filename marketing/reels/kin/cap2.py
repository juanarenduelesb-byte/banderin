import sys,os
from playwright.sync_api import sync_playwright
mode=sys.argv[1]; cfgn=os.environ.get('CFG','cfg'); out='/home/claude/reels/kin/fr'; os.makedirs(out,exist_ok=True)
out=os.environ.get("OUT",out); os.makedirs(out,exist_ok=True)
cfg=open(f'/home/claude/reels/kin/{cfgn}.js').read()
with sync_playwright() as p:
    b=p.chromium.launch(); pg=b.new_page(viewport={'width':1080,'height':1920})
    pg.goto('http://127.0.0.1:8772/_r/kin.html'); pg.wait_for_timeout(1500)
    pg.evaluate(cfg+';prep(CFG);window.CFG=CFG'); pg.wait_for_timeout(300)
    if mode=='stills':
        for t in sys.argv[2:]:
            pg.evaluate(f'render({t})'); pg.screenshot(path=f'/home/claude/reels/kin/st_{cfgn}_{t}.jpg',type='jpeg',quality=80)
    else:
        n=int(pg.evaluate('CFG.dur')*30)
        for i in range(n):
            pg.evaluate(f'render({i/30})'); pg.screenshot(path=f'{out}/{i:04d}.jpg',type='jpeg',quality=90)
    b.close()
