"""Make a standalone, offline theme preview with no third-party dependencies."""
import re, json, base64
from pathlib import Path
p=Path(__file__).resolve().parent
src=p.parent/'src'
def image(name):
    return 'data:image/webp;base64,'+base64.b64encode((p.parent/'assets'/name).read_bytes()).decode()
kitty=image('hello-kitty.webp')
c=json.loads((src/'themes.json').read_text())
c['base']=':root{--ps-kitty:url("'+kitty+'");--ps-bunny:url("'+image('bunnies.webp')+'");}'+(src/'base.css').read_text()
c['coat']=(src/'pearl.css').read_text()
s=(p/'page.html').read_text().replace('KITTY_URI',kitty).replace('<div class="wrapper">',(p/'icons.svg').read_text()+'<div class="wrapper">')
s=re.sub(r'@(\w+)@',r'<svg fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><use href="#\1"/></svg>',s)
s=s.replace('CONFIG',json.dumps(c,ensure_ascii=False).replace('<','\\u003c'))
(p.parent/'preview.html').write_text(s)
