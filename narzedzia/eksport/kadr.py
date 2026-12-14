# Ustawia w mapie widok gry (azymut 22,5°, przybliżenie 10, Żuraw w punkcie 960×320 kadru 1624×863)
# i zapisuje cel kamery oraz obrys kadru na gruncie do kadr.json.
# Użycie: python3 kadr.py /ścieżka/do/mapy/t.html [kadr.json] [zrzut.png]
import sys, asyncio, json
CHROME = '/usr/bin/google-chrome'
from playwright.async_api import async_playwright
async def main():
    W,H=1624,863
    async with async_playwright() as p:
        b = await p.chromium.launch(executable_path=CHROME, args=['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist'])
        pg = await b.new_page(viewport={'width':W,'height':H})
        await pg.goto('file://'+sys.argv[1], wait_until='domcontentloaded', timeout=120000)
        await pg.wait_for_function('window.__ready===true', timeout=180000, polling=1000)
        await pg.evaluate("document.querySelectorAll('.panel,#credits,#ui,.bar').forEach(e=>e.style.display='none')")
        r=await pg.evaluate(f"""(()=>{{const M=__MED,c=__cam,V=c.position.constructor;M.ISO.azim=22.5*Math.PI/180;c.zoom=10;c.updateProjectionMatrix();
        const put=(tx,tz)=>{{__ctl.target.set(tx,0,tz);M.isoPose(c,__ctl.target);__ctl.update();c.updateMatrixWorld();}};
        const pr=(x,z)=>{{const v=new V(x,0,z).project(c);return [(v.x+1)/2*{W},(1-v.y)/2*{H}];}};
        let tx=323,tz=-5; for(let k=0;k<4;k++){{put(tx,tz);const p=pr(323.08,-5.15);const want=[960,320];
          // numeric jacobian
          const e=1;put(tx+e,tz);const px=pr(323.08,-5.15);put(tx,tz+e);const pz=pr(323.08,-5.15);put(tx,tz);
          const a=[(px[0]-p[0]),(px[1]-p[1])],bb=[(pz[0]-p[0]),(pz[1]-p[1])];const d=[want[0]-p[0],want[1]-p[1]];const det=a[0]*bb[1]-a[1]*bb[0];
          tx+=(d[0]*bb[1]-d[1]*bb[0])/det; tz+=(a[0]*d[1]-a[1]*d[0])/det;}}
        put(tx,tz);
        const un=(sx,sy)=>{{const v=new V(sx/{W}*2-1,1-sy/{H}*2,-1).unproject(c);const dir=new V(0,0,-1).applyQuaternion(c.quaternion);const t=-v.y/dir.y;return [v.x+dir.x*t,v.z+dir.z*t];}};
        return {{tx,tz,zur:pr(323.08,-5.15),corners:[un(0,0),un({W},0),un({W},{H}),un(0,{H})],up:new V(0,1,0).applyQuaternion(c.quaternion).toArray(),fwd:new V(0,0,-1).applyQuaternion(c.quaternion).toArray(),half:(c.top-c.bottom)/2/c.zoom,asp:{W}/{H}}};}})()""")
        await pg.wait_for_timeout(3000)
        await pg.screenshot(path=sys.argv[3] if len(sys.argv)>3 else "kadr_mapa.png")
        json.dump(r,open(sys.argv[2] if len(sys.argv)>2 else 'kadr.json','w')); print(json.dumps(r))
        await b.close()
asyncio.run(main())
