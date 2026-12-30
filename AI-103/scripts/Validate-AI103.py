"""Offline checks of portal inventory, references, layouts' markup, SVG and HTTP. No Azure."""
from pathlib import Path
from html.parser import HTMLParser
from xml.etree import ElementTree as ET
from urllib.parse import urlsplit
from urllib.request import urlopen, Request
from urllib.error import HTTPError
import json, subprocess, sys, time, socket

root=Path(__file__).resolve().parent.parent
labs=json.loads((root/'data/labs.json').read_text(encoding='utf-8'))
assert [x['id'] for x in labs]==[f'{i:02}' for i in range(19)]
assert sum(x['state']=='preparada' for x in labs)==2
assert sum(x['state']=='pendiente' for x in labs)==17
assert all(x['tenant']=='azure' for x in labs)
svg=list((root/'arquitecturas').glob('*.svg'))
assert len(svg)==23
for p in svg:
    tree=ET.parse(p)
    assert tree.getroot().tag=='{http://www.w3.org/2000/svg}svg'

class Inspect(HTMLParser):
    def __init__(self):
        super().__init__(); self.refs=[]; self.cards=[]; self.copy=0;self.h1=0
    def handle_starttag(self,tag,attrs):
        a=dict(attrs)
        if tag=='h1':self.h1+=1
        if 'data-card' in a:self.cards.append(a['data-id'])
        if tag=='pre' and 'data-copy' in a:self.copy+=1
        for k in ('href','src'):
            if k in a:self.refs.append(a[k])

html=list(root.glob('*.html'))+list((root/'demos').glob('*.html'))
assert len(html)==21
for p in html:
    inspector=Inspect()
    inspector.feed(p.read_text(encoding='utf-8'))
    assert inspector.h1==1,p
    for r in inspector.refs:
        u=urlsplit(r)
        if u.scheme or not u.path:continue
        dest=(p.parent/u.path).resolve()
        assert dest.is_file(),(p.name,r)
    if p.name=='index.html':assert inspector.cards==[f'{i:02}' for i in range(19)]
    if p.name in ('demo-00.html','demo-01.html'):assert inspector.copy>=3
    elif p.name.startswith('demo-'):assert inspector.copy==0

# Avoid collisions with a running instructor portal.
with socket.socket() as s:
    s.bind(('127.0.0.1',0));port=s.getsockname()[1]
base=f'http://127.0.0.1:{port}'
proc=subprocess.Popen([sys.executable,str(root/'scripts/Serve-AI103.py'),'--no-browser','--port',str(port)],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
try:
    for i in range(30):
        try:
            with urlopen(base+'/index.html',timeout=1) as r:assert r.status==200
            break
        except OSError:time.sleep(.1)
    else:raise AssertionError('server not ready')
    for p in html+svg:
        with urlopen(base+'/'+p.relative_to(root).as_posix(),timeout=2) as r:assert r.status==200
    with urlopen(base+'/__ai103/profiles',timeout=2) as r:
        d=json.load(r)
        assert set(d['profiles'])=={'azure','copilot','antiguo'}
        for value in d['profiles'].values():assert set(value)<= {'configured','maskedId','maskedSubscriptionId','region'}
    for route in ['/.gitignore','/.env','/config/profiles.json','/scripts/__pycache__/','/../project_sources/01-LAB-MCT-CREACION.md']:
        for method in ['GET','HEAD']:
            try:
                urlopen(Request(base+route,method=method),timeout=2)
                raise AssertionError((route,method))
            except HTTPError as e:assert e.code in (403,404)
finally:
    proc.terminate();proc.wait(timeout=5)
print('OK: 19 labs (2 preparados, 17 pendientes); 21 HTML, 23 SVG; referencias y HTTP local; rutas privadas bloqueadas.')
