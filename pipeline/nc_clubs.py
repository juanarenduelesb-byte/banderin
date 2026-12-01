import sys as _s, os as _o; _s.path.insert(0, _o.path.dirname(_o.path.abspath(__file__))); import red  # BanderinBot: robots.txt, pausa e identificación
import re,json,html as H,urllib.request
# Directorio de clubes de NextCaddy. Desde el 1/12/2026 está en /provincias (antes /provincias/28):
# comunidades en a[data-region-link], provincias en section[data-region], clubes en a[href=/club/CODIGO].
h=urllib.request.urlopen(urllib.request.Request('https://www.nextcaddy.com/provincias',headers={'User-Agent':'Mozilla/5.0 (Banderin)'}),timeout=40).read().decode('utf8','ignore')
h=re.sub(r'<svg.*?</svg>','',h,flags=re.S)
txt=lambda s:H.unescape(re.sub(r'<[^>]+>|\s+',' ',s)).strip()
regiones={n:txt(re.sub(r'<img[^>]*>','',t)) for n,t in re.findall(r'data-region-link="(\d+)"[^>]*>\s*<span class="npd-region-name">(.*?)</span>',h,re.S)}
clubs=[]
for sec in re.split(r'(?=<section class="npd-province")',h)[1:]:
    m=re.search(r'data-region="(\d+)"',sec); hdr=regiones.get(m.group(1)) if m else None
    for code,card in re.findall(r'href="/club/([A-Z0-9]+)"[^>]*>(.*?)</a>',sec,re.S):
        n=re.search(r'nxt-card-title">(.*?)</h4>',card,re.S); c=re.search(r'nxt-card-description">(.*?)</p>',card,re.S)
        clubs.append({'code':code,'name':txt(n.group(1)) if n else '','city':txt(c.group(1)) if c else '','hdr':hdr})
assert len(clubs)>100, 'Lista de clubes NextCaddy sospechosamente corta'
assert all(c['hdr'] for c in clubs), 'Clubes sin comunidad: ha cambiado la página de NextCaddy'
json.dump(clubs,open('/home/claude/scr/nc_clubs.json','w'),ensure_ascii=False);print('clubes NextCaddy',len(clubs))
