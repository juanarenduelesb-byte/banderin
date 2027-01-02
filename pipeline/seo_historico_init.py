"""Crea pipeline/datos/seo_historico.json a partir del historial de git (se ejecuta una vez).

Recoge cada página de /torneos-golf/ que existió y ya no existe: los clubes (nombre, ciudad,
provincia y comunidad) para seguir teniendo su página, y el destino de las demás para redirigirlas.
"""
import json, re, subprocess, html
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'pipeline' / 'datos' / 'seo_historico.json'

def git(*a):
    return subprocess.run(['git', *a], cwd=ROOT, capture_output=True, text=True, check=True).stdout

# Último commit en que se borró cada index.html
dele = {}
cur = None
for ln in git('log', '--all', '--diff-filter=D', '--name-only', '--pretty=@%H', '--', 'site/torneos-golf').splitlines():
    if ln.startswith('@'):
        cur = ln[1:]
    elif ln.endswith('index.html') and ln not in dele:
        dele[ln] = cur  # el log va del más reciente al más antiguo: nos quedamos con el último borrado
vivos = {str(p.relative_to(ROOT)) for p in (ROOT / 'site' / 'torneos-golf').rglob('index.html')}
gone = {f: c for f, c in dele.items() if f not in vivos}

reg = json.loads(OUT.read_text()) if OUT.exists() else {'clubs': {}, 'rutas': {}}
# cat-file en lote
req = ''.join('%s^:%s\n' % (c, f) for f, c in gone.items())
p = subprocess.run(['git', 'cat-file', '--batch'], cwd=ROOT, input=req.encode(), capture_output=True, check=True).stdout
i = 0
files = list(gone)
k = 0
while i < len(p):
    nl = p.index(b'\n', i)
    hdr = p[i:nl].decode().split()
    i = nl + 1
    f = files[k]; k += 1
    if len(hdr) < 3 or hdr[1] != 'blob':
        continue
    n = int(hdr[2]); doc = p[i:i + n].decode('utf-8', 'replace'); i += n + 1
    path = '/' + f[len('site/'):-len('index.html')]
    crumbs = re.findall(r'<li>(?:<a href="([^"]*)">)?([^<]*)', (re.search(r'<nav class="crumbs".*?</nav>', doc, re.S) or [''])[0] if re.search(r'<nav class="crumbs".*?</nav>', doc, re.S) else '')
    crumbs = [(h, html.unescape(t)) for h, t in crumbs]
    parents = [h for h, _ in crumbs if h and h != '/' and h != path]
    if path.startswith('/torneos-golf/club/'):
        sg = path.split('/')[3]
        loc = re.search(r'"addressLocality": *"([^"]*)", *"addressRegion": *"([^"]*)"', doc)
        ccaa = crumbs[2][1] if len(crumbs) > 3 else ''
        reg['clubs'].setdefault(sg, {'name': crumbs[-1][1] if crumbs else sg, 'city': loc.group(1) if loc else '',
                                     'prov': loc.group(2) if loc else '', 'ccaa': ccaa})
    else:
        reg['rutas'].setdefault(path, parents[-1] if parents else '/torneos-golf/')
OUT.write_text(json.dumps(reg, ensure_ascii=False, indent=0, sort_keys=True) + '\n', encoding='utf-8')
print('clubes %d, rutas %d' % (len(reg['clubs']), len(reg['rutas'])))
