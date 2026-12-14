# Eksport widocznego fragmentu mapy (geometria w kadrze + margines na cienie, obrysy, woda) do export_raw.json.
# Użycie: python3 eksport.py /ścieżka/do/mapy/t.html [kadr.json] [export_raw.json]
import sys, asyncio, json, os
CHROME = '/usr/bin/google-chrome'
TU = os.path.dirname(os.path.abspath(__file__))
from playwright.async_api import async_playwright
async def main():
    v=json.load(open(sys.argv[2] if len(sys.argv)>2 else 'kadr.json'))
    js=open(os.path.join(TU,'eksport.js')).read().replace('%TX%',str(v['tx'])).replace('%TZ%',str(v['tz'])).replace('%MARGIN%','1.3')
    async with async_playwright() as p:
        b = await p.chromium.launch(executable_path=CHROME, args=['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist','--js-flags=--max-old-space-size=6000'])
        pg = await b.new_page(viewport={'width':1624,'height':863})
        await pg.goto('file://'+sys.argv[1], wait_until='domcontentloaded', timeout=120000)
        await pg.wait_for_function('window.__ready===true', timeout=180000, polling=1000)
        await pg.wait_for_timeout(2000)
        s=await pg.evaluate(js)
        open(sys.argv[3] if len(sys.argv)>3 else 'export_raw.json','w').write(s)
        await b.close()
asyncio.run(main())
