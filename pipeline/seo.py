#!/usr/bin/env python3
"""Banderín - páginas para buscadores.

Lee site/data.js y genera, sin JavaScript, lo que Google necesita para
entender y posicionar la web:

  site/torneos-golf/index.html                 todas las comunidades
  site/torneos-golf/<comunidad>/index.html     una por comunidad
  site/torneos-golf/<comunidad>/<provincia>/   una por provincia
  site/torneos-golf/[<comunidad>/[<provincia>/]]este-fin-de-semana/   lo que se juega este finde
  site/torneos-golf/[<comunidad>/]navidad/     torneos de Navidad (y otras temporadas de TEMPORADAS)
  site/en/index.html                           portada en inglés (copia de index.html)
  site/sitemap.xml
  y rellena en site/index.html los enlaces del pie y la descripción.

Se ejecuta cada día después de actualizar los datos (ver
.github/workflows/actualizar.yml) y antes de cada publicación manual:

  python3 pipeline/seo.py
"""
import datetime as dt
import html
import json
import re
import shutil
import unicodedata
from pathlib import Path
from zoneinfo import ZoneInfo

BASE = 'https://banderin.es'
SITE = Path(__file__).resolve().parent.parent / 'site'
HUB = 'torneos-golf'
TODAY = dt.datetime.now(ZoneInfo('Europe/Madrid')).date()
ISO = TODAY.isoformat()

# Comunidad -> (nombre corto para titulares, provincias). Las comunidades de
# una sola provincia no tienen páginas de provincia: serían la misma página.
CCAA = {
    'Andalucía': ('Andalucía', ['Almería', 'Cádiz', 'Córdoba', 'Granada', 'Huelva', 'Jaén', 'Málaga', 'Sevilla']),
    'Aragón': ('Aragón', ['Huesca', 'Teruel', 'Zaragoza']),
    'Principado de Asturias': ('Asturias', []),
    'Illes Balears': ('Baleares', []),
    'Canarias': ('Canarias', ['Las Palmas', 'Santa Cruz de Tenerife']),
    'Cantabria': ('Cantabria', []),
    'Castilla y León': ('Castilla y León', ['Ávila', 'Burgos', 'León', 'Palencia', 'Salamanca', 'Segovia', 'Soria', 'Valladolid', 'Zamora']),
    'Castilla-La Mancha': ('Castilla-La Mancha', ['Albacete', 'Ciudad Real', 'Cuenca', 'Guadalajara', 'Toledo']),
    'Cataluña': ('Cataluña', ['Barcelona', 'Girona', 'Lleida', 'Tarragona']),
    'Comunitat Valenciana': ('la Comunidad Valenciana', ['Alicante', 'Castellón', 'Valencia']),
    'Extremadura': ('Extremadura', ['Badajoz', 'Cáceres']),
    'Galicia': ('Galicia', ['A Coruña', 'Lugo', 'Ourense', 'Pontevedra']),
    'Comunidad de Madrid': ('Madrid', []),
    'Región de Murcia': ('Murcia', []),
    'Comunidad Foral de Navarra': ('Navarra', []),
    'País Vasco': ('el País Vasco', ['Álava', 'Bizkaia', 'Gipuzkoa']),
    'La Rioja': ('La Rioja', []),
    'Ceuta': ('Ceuta', []),
    'Melilla': ('Melilla', []),
}
SLUG = {'Principado de Asturias': 'asturias', 'Illes Balears': 'baleares', 'Comunitat Valenciana': 'comunidad-valenciana',
        'Comunidad de Madrid': 'madrid', 'Región de Murcia': 'murcia', 'Comunidad Foral de Navarra': 'navarra'}
# Lo que la gente busca además del nombre oficial.
ALIAS = {
    'Illes Balears': 'Mallorca, Menorca e Ibiza',
    'Canarias': 'Tenerife, Gran Canaria, Lanzarote y Fuerteventura',
    'Las Palmas': 'Gran Canaria, Lanzarote y Fuerteventura',
    'Santa Cruz de Tenerife': 'Tenerife, La Palma y La Gomera',
    'Málaga': 'la Costa del Sol',
    'Cádiz': 'Sotogrande y la costa gaditana',
    'Alicante': 'la Costa Blanca',
    'Girona': 'la Costa Brava',
}
MES = ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre']
DIA = ['lun', 'mar', 'mié', 'jue', 'vie', 'sáb', 'dom']
DIA_LARGO = ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo']
# Fin de semana igual que «Este finde» en site/app.js: el sábado que viene (o el de ayer si hoy es domingo)
# y el domingo; si ya ha empezado, desde hoy.
_SAT = TODAY + dt.timedelta(days=(5 - TODAY.weekday()) % 7) if TODAY.weekday() != 6 else TODAY - dt.timedelta(days=1)
WE = (max(_SAT, TODAY).isoformat(), (_SAT + dt.timedelta(days=1)).isoformat())
FINDE = 'este-fin-de-semana'
# Temporadas con página propia («torneos de golf de Navidad»). Un torneo entra si se juega dentro de la ventana
# o si lleva la fiesta en el nombre y se juega cerca (ventana de nombre). Las ventanas pueden cruzar el año.
TEMPORADAS = [
    {'slug': 'navidad', 'nombre': 'Navidad', 'ini': (12, 20), 'fin': (1, 6), 'kw_ini': (12, 1), 'kw_fin': (1, 15),
     'kw': r'navid|nadal|nochebuena|nochevieja|a[nñ]o nuevo|reyes|christmas|xmas|turr[oó]n|bel[eé]n|pap[aá] noel|santa claus|san silvestre|inocentes',
     'dias': [((12, 24), 'Nochebuena'), ((12, 25), 'Navidad'), ((12, 31), 'Nochevieja'), ((1, 1), 'Año Nuevo'), ((1, 6), 'Reyes')]},
]
# Categorías con página propia («torneos de golf senior en Andalucía»). Se reconocen por los campos que ya trae cada torneo
# (cat o sex), nunca por adivinar el nombre. Con menos de MIN_TEMP torneos: España en noindex, comunidad sin página.
CATEGORIAS = [
    {'slug': 'senior', 'h': 'senior', 'corto': 'Senior', 'campo': 'cat', 'valor': 'Senior', 'golf': 'golf senior',
     'quien': ('¿Quién puede jugar un torneo senior?',
               'Jugadores a partir de la edad que fije cada convocatoria, con licencia en vigor. La edad mínima, el hándicap '
               'y si es solo para socios cambian de un torneo a otro: la ficha oficial lo indica.')},
    {'slug': 'juvenil', 'h': 'juveniles', 'corto': 'Juveniles', 'campo': 'cat', 'valor': 'Juvenil', 'golf': 'golf juvenil',
     'quien': ('¿Quién puede jugar un torneo juvenil?',
               'Jugadores de las categorías de formación (benjamín, alevín, infantil, cadete, júnior...) con licencia en vigor. '
               'Cada convocatoria fija sus edades y límites de hándicap: la ficha oficial lo indica.')},
    {'slug': 'femenino', 'h': 'femeninos', 'corto': 'Femeninos', 'campo': 'sex', 'valor': 'Femenino', 'golf': 'golf femenino',
     'quien': ('¿Quién puede jugar un torneo femenino?',
               'Jugadoras con licencia en vigor. Algunos son abiertos y otros solo para socias del club, con sus propios límites '
               'de hándicap o edad: la ficha oficial de cada torneo lo indica.')},
]
MIN_TEMP = 3  # con menos torneos la página de temporada no se indexa (España) o no se genera (comunidad)
e = html.escape

# Marca: «banderin» a secas lo acaparan las tiendas de banderines; Google tiene que saber que Banderín = banderin.es.
MARCA = 'Banderín (banderin.es)'
TITULO_PORTADA = 'Torneos de golf abiertos y amateur en España %d | Banderín' % TODAY.year
TITULO_PORTADA_EN = 'Golf tournaments in Spain: calendar | %s' % MARCA
MARCA_DESC = ('Todos los torneos de golf amateur de España en un solo sitio: calendario, inscripción y precios de federaciones '
              'y clubes, revisados cada mañana.')
MARCA_LD = {'@context': 'https://schema.org', '@graph': [
    {'@type': 'WebSite', '@id': BASE + '/#web', 'url': BASE + '/', 'name': 'Banderín', 'alternateName': ['banderin.es', 'Banderín golf'],
     'description': MARCA_DESC, 'inLanguage': ['es', 'en'], 'publisher': {'@id': BASE + '/#org'}},
    {'@type': 'Organization', '@id': BASE + '/#org', 'name': 'Banderín', 'alternateName': 'banderin.es', 'url': BASE + '/',
     'logo': {'@type': 'ImageObject', 'url': BASE + '/icons/icon-512.png', 'width': 512, 'height': 512},
     'image': BASE + '/og.jpg', 'description': MARCA_DESC, 'email': 'juanarenduelesb@gmail.com',
     'sameAs': ['https://www.instagram.com/banderin.es/'], 'parentOrganization': {'@id': 'https://esclusa.eu/#org'}},
    {'@type': 'Organization', '@id': 'https://esclusa.eu/#org', 'name': 'Esclusa', 'url': 'https://esclusa.eu'}]}


def miles(n):
    return '{:,}'.format(n).replace(',', '.')


def slug(s):
    s = unicodedata.normalize('NFKD', s).encode('ascii', 'ignore').decode().lower()
    return re.sub(r'[^a-z0-9]+', '-', s).strip('-')


def ccaa_slug(c):
    return SLUG.get(c) or slug(c)


def load(name, src):
    i = src.index('window.%s=' % name) + len('window.%s=' % name)
    return json.JSONDecoder().raw_decode(src, i)[0]


def d(s):
    return dt.date.fromisoformat(s)


def fday(s):
    x = d(s)
    return '%s %d %s' % (DIA[x.weekday()], x.day, MES[x.month - 1][:3])


def flong(s):
    x = d(s)
    return '%d de %s' % (x.day, MES[x.month - 1])


def eur(p):
    if p is None:
        return ''
    if p == 0:
        return 'Gratis'
    return ('%.2f' % p).rstrip('0').rstrip('.').replace('.', ',') + ' €'


def is_open(t):
    return bool(t.get('op') and t.get('cl') and t['op'] <= ISO <= t['cl'])


def safe_url(u):
    return u if isinstance(u, str) and re.match(r'^https?://', u) else ''


def plural(n, one, many):
    return '%d %s' % (n, one if n == 1 else many)


# ---------------------------------------------------------------- plantilla

def _ver(name):
    import hashlib
    f = SITE / name
    return hashlib.sha1(f.read_bytes()).hexdigest()[:10] if f.exists() else '0'


def versionar(html):
    """Pone ?v=<huella> a los scripts y estilos propios. Cloudflare obliga a los navegadores a guardar
    los .js 4 horas, con la huella en el enlace, en cuanto cambia el archivo el navegador pide el nuevo."""
    html = re.sub(r'(<script src="/)([\w.-]+\.js)(?:\?v=\w+)?(")', lambda m: m.group(1) + m.group(2) + '?v=' + _ver(m.group(2)) + m.group(3), html)
    html = re.sub(r'(<script src="/app\.js\?v=\w+")(?: data-pasados="\w+")?', lambda m: m.group(1) + ' data-pasados="%s"' % _ver('pasados.js'), html)
    return html


CSS_LINK = '<link rel="stylesheet" href="/seo.css?v=%s">' % _ver('seo.css')


def head(title, desc, path, robots='index,follow,max-image-preview:large', ld=()):
    url = BASE + path
    out = ['<!DOCTYPE html>', '<html lang="es">', '<head>', '<meta charset="utf-8">',
           '<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">',
           '<title>%s</title>' % e(title),
           '<meta name="description" content="%s">' % e(desc),
           '<link rel="canonical" href="%s">' % url,
           '<meta name="robots" content="%s">' % robots,
           '<meta property="og:type" content="website">', '<meta property="og:site_name" content="Banderín">',
           '<meta property="og:title" content="%s">' % e(title), '<meta property="og:description" content="%s">' % e(desc),
           '<meta property="og:url" content="%s">' % url, '<meta property="og:image" content="%s/og.jpg?v=2">' % BASE,
           '<meta property="og:image:width" content="1200">', '<meta property="og:image:height" content="630">',
           '<meta property="og:locale" content="es_ES">', '<meta name="twitter:card" content="summary_large_image">',
           '<meta name="theme-color" content="#163D2B">',
           '<link rel="icon" href="/icons/icon.svg" type="image/svg+xml">',
           '<link rel="icon" href="/icons/favicon-32.png" sizes="32x32" type="image/png">',
           '<link rel="apple-touch-icon" href="/icons/apple-touch-icon.png">',
           '<link rel="preload" href="/fonts/instrument-serif-latin-400-normal.woff2" as="font" type="font/woff2" crossorigin>',
           CSS_LINK]
    for block in ld:
        out.append('<script type="application/ld+json">%s</script>' % json.dumps(block, ensure_ascii=False).replace('</', '<\\/'))
    out.append('</head>')
    return '\n'.join(out)


def topbar():
    return ('<header class="top"><a class="brand" href="/" aria-label="Banderín, inicio">'
            '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M7 3v17" stroke="#F4F1E8" stroke-width="2" stroke-linecap="round"/>'
            '<path d="M8 3.5l10 3.6L8 10.6z" fill="#C9A86A"/></svg><span>banderín</span></a>'
            '<nav aria-label="Principal"><a href="/#lista">Torneos</a><a href="/#calendario">Calendario</a>'
            '<a href="/%s/">Por comunidad</a><a href="/social/">Social</a></nav></header>' % HUB)


def crumbs(items):
    """items: [(nombre, ruta)]; el último es la página actual."""
    li = []
    for i, (n, p) in enumerate(items):
        li.append('<li>%s</li>' % (e(n) if i == len(items) - 1 else '<a href="%s">%s</a>' % (p, e(n))))
    ld = {'@context': 'https://schema.org', '@type': 'BreadcrumbList', 'itemListElement': [
        {'@type': 'ListItem', 'position': i + 1, 'name': n, 'item': BASE + p} for i, (n, p) in enumerate(items)]}
    return '<nav class="crumbs" aria-label="Estás en"><ol>%s</ol></nav>' % ''.join(li), ld


def footer(regions_html):
    return ('<footer class="foot"><div class="fin">%s'
            '<p class="disc">Banderín reúne los torneos que publican federaciones, clubes y plataformas de inscripción, '
            'y los revisa cada mañana. No organiza torneos ni gestiona inscripciones: confirma siempre fechas y precio '
            'en la web del organizador. Lo hace un jugador de golf con un objetivo: que encontrar torneo sea fácil y que el golf crezca entre todos.</p>'
            '<p class="legal"><a href="/#aviso-legal">Aviso legal</a><a href="/#privacidad">Privacidad</a>'
            '<a href="/#cookies">Cookies</a><a href="/#terminos">Términos de uso</a>'
            '<a href="https://www.instagram.com/banderin.es/" target="_blank" rel="noopener noreferrer">Instagram</a></p>'
            '<a class="byesc" href="https://esclusa.eu" target="_blank" rel="noopener noreferrer">Un proyecto de <b>esclusa</b></a>'
            '</div></footer>' % regions_html)


def regions_nav(counts, current=None):
    a = []
    for c in sorted(CCAA, key=slug):
        n = counts.get(c, 0)
        if not n:
            continue
        name = CCAA[c][0].replace('la Comunidad', 'Comunidad').replace('el País', 'País')
        cls = ' aria-current="page"' if c == current else ''
        a.append('<a href="/%s/%s/"%s>%s <span>%d</span></a>' % (HUB, ccaa_slug(c), cls, e(name), n))
    return '<section class="regions"><h2>Torneos de golf por comunidad</h2><nav>%s</nav></section>' % ''.join(a)


def event_ld(t):
    # Google pide una dirección en cada evento: sin localidad se usa la provincia, y no se envían campos vacíos.
    prov = t.get('prov') if t.get('prov') not in (None, '', 'Por confirmar') else (t.get('ccaa') or '')
    adr = {'@type': 'PostalAddress', 'addressLocality': t.get('city') or prov, 'addressRegion': prov, 'addressCountry': 'ES'}
    loc = {'@type': 'Place', 'name': t.get('club') or t.get('campo') or 'Campo de golf',
           'address': {k: v for k, v in adr.items() if v}}
    if t.get('ll'):
        loc['geo'] = {'@type': 'GeoCoordinates', 'latitude': t['ll'][0], 'longitude': t['ll'][1]}
    ev = {'@type': 'SportsEvent', 'name': t['n'], 'startDate': t['s'], 'endDate': t.get('e') or t['s'],
          'eventStatus': 'https://schema.org/EventScheduled',
          'eventAttendanceMode': 'https://schema.org/OfflineEventAttendanceMode',
          'sport': 'Golf', 'location': loc, 'image': [BASE + '/og.jpg?v=2'],
          'description': ' - '.join(x for x in [t.get('cat'), t.get('mod'), t.get('form'), t.get('club')] if x)}
    u = safe_url(t.get('url'))
    if u:
        ev['url'] = u
    # Organizador: el club, o la federación si la organiza ella. Su url es la ficha oficial del torneo,
    # la única dirección del organizador que publicamos (no inventamos webs).
    via = t.get('via') or ''
    if t.get('org') == 'Federación' and 'ederaci' in via:
        org = via
    else:
        org = t.get('club') or (via if via not in ('Golf Directo', 'Club') else None)
    if org:
        ev['organizer'] = {'@type': 'Organization', 'name': org}
        if u:
            ev['organizer']['url'] = u
    # Oferta: el enlace de inscripción. Solo ponemos precio y fecha de apertura cuando el organizador los publica.
    if u:
        off = {'@type': 'Offer', 'url': u}
        if t.get('price') is not None:
            off['price'] = t['price']
            off['priceCurrency'] = 'EUR'
        if t.get('op'):
            off['validFrom'] = t['op']
        off['availability'] = 'https://schema.org/InStock' if is_open(t) else 'https://schema.org/PreOrder' if t.get('op', '') > ISO else 'https://schema.org/SoldOut' if t.get('cl') and t['cl'] < ISO else 'https://schema.org/InStock'
        ev['offers'] = off
    return ev


PAGINAS_TORNEO = False  # una página por torneo: apagado (contenido fino y duplicados; los clubes son mejor apuesta)
TPATH = {}  # enlace del torneo -> ruta de su página propia; se rellena en main()


def tid(u):
    """Mismo identificador que tid() en site/app.js y functions/t/[id].js: FNV-1a del enlace, en base 36."""
    h = 2166136261
    b = (u or '').encode('utf-16-le')
    for i in range(0, len(b), 2):
        h ^= b[i] | (b[i + 1] << 8)
        h = (h * 16777619) & 0xFFFFFFFF
    n, out = h, ''
    while True:
        n, r = divmod(n, 36)
        out = '0123456789abcdefghijklmnopqrstuvwxyz'[r] + out
        if not n:
            return out


PLACES = {}  # ruta de comunidad o provincia -> nombre corto; se rellena en main() (enlaces de la portada)
HIST_FILE = Path(__file__).resolve().parent / 'datos' / 'seo_historico.json'  # clubes y páginas que existieron
CLUBS = {}  # slug del club -> {'name','path',...}; se rellena en main() antes de generar páginas
MIN_CLUB = 2  # un club tiene página propia con 2 o más torneos próximos (con menos sería contenido fino)


def club_link(name, here=None):
    c = CLUBS.get(slug(name or ''))
    if not c or c['path'] == here:
        return e(name)
    return '<a href="%s">%s</a>' % (c['path'], e(name))


def tlink(t):
    p = TPATH.get(t.get('url'))
    return '<a href="%s">%s</a>' % (p, e(t['n'])) if p else e(t['n'])


def event_li(t, here=None):
    u = safe_url(t.get('url'))
    meta = ' - '.join([club_link(t['club'], here)] * bool(t.get('club')) + [e(x) for x in [
        t.get('city') if t.get('city') and t.get('city') != t.get('club') else None, t.get('cat'), t.get('mod')] if x])
    when = fday(t['s']) + (' – ' + fday(t['e']) if t.get('e') and t['e'] != t['s'] else '')
    side = []
    if 'golfdirecto.com' in (t.get('url') or ''):
        meta += (' - ' if meta else '') + 'Fuente: golfdirecto.com'
    if t.get('price') is not None:
        side.append('<span class="price">%s</span>' % e(eur(t['price'])))
    if is_open(t):
        side.append('<span class="open">Inscripción abierta</span>')
    btn = ('<a class="btn" href="%s" target="_blank" rel="noopener">%s</a>' % (e(u), 'Inscribirse' if is_open(t) else 'Ver ficha')) if u else ''
    return ('<li class="ev"><time datetime="%s">%s</time><div class="what"><h3>%s</h3><p>%s</p></div>'
            '<div class="side">%s%s</div></li>' % (t['s'], e(when), tlink(t), meta, ''.join(side), btn))


def month_groups(ts, here=None):
    out, cur = [], None
    for t in ts:
        m = t['s'][:7]
        if m != cur:
            if cur:
                out.append('</ol></section>')
            y, mm = m.split('-')
            out.append('<section class="month"><h2>%s de %s</h2><ol class="evs">' % (MES[int(mm) - 1].capitalize(), y))
            cur = m
        out.append(event_li(t, here))
    if cur:
        out.append('</ol></section>')
    return ''.join(out)


def in_weekend(t):
    return t['s'] <= WE[1] and (t.get('e') or t['s']) >= WE[0]


def we_label():
    """«sábado 5 y domingo 6 de diciembre» (o solo el domingo si ya es domingo)."""
    a, b = d(WE[0]), d(WE[1])
    if a == b:
        return '%s %d de %s' % (DIA_LARGO[b.weekday()], b.day, MES[b.month - 1])
    if a.month == b.month:
        return '%s %d y %s %d de %s' % (DIA_LARGO[a.weekday()], a.day, DIA_LARGO[b.weekday()], b.day, MES[b.month - 1])
    return '%s %d de %s y %s %d de %s' % (DIA_LARGO[a.weekday()], a.day, MES[a.month - 1], DIA_LARGO[b.weekday()], b.day, MES[b.month - 1])


def we_short():
    """«5-6 dic» para el título."""
    a, b = d(WE[0]), d(WE[1])
    if a == b:
        return '%d %s' % (b.day, MES[b.month - 1][:3])
    return ('%d-%d %s' % (a.day, b.day, MES[b.month - 1][:3])) if a.month == b.month else ('%d %s-%d %s' % (a.day, MES[a.month - 1][:3], b.day, MES[b.month - 1][:3]))


def fit(*titles):
    """El primer título que cabe en 60 caracteres (Google corta los más largos); si ninguno, el último."""
    return next((x for x in titles if len(x) <= 60), titles[-1])


def we_link(path, n):
    return '<a class="btn ghost" href="%s%s/">Este fin de semana: %s</a>' % (path, FINDE, plural(n, 'torneo', 'torneos'))


def weekend_page(path, place, ts_all, crumb_items, extra_nav, counts, current_ccaa, cal=None, by_ccaa=False):
    """Página «Torneos de golf este fin de semana en <lugar>». Devuelve True si tiene torneos (indexable)."""
    ts = [t for t in ts_all if in_weekend(t)]
    n = len(ts)
    lbl = we_label()
    title = fit('Torneos de golf este fin de semana en %s | Banderín' % place,
                'Torneos de golf este finde en %s | Banderín' % place,
                'Torneos de golf este fin de semana en %s' % place)
    if n:
        desc = ('%s de golf este fin de semana (%s) en %s, con su club y el enlace para inscribirte. '
                'Revisado cada mañana.' % (plural(n, 'torneo', 'torneos').capitalize(), we_short(), place))
        opn = sum(1 for t in ts if is_open(t))
        clubs = len({t.get('club') for t in ts if t.get('club')})
        intro = 'Este fin de semana (%s) se %s %s de golf en %s, en %s. ' % (
            lbl, 'juega' if n == 1 else 'juegan', plural(n, 'torneo', 'torneos'), place, plural(clubs, 'club', 'clubes'))
        if opn:
            intro += ('%d siguen con la inscripción abierta. ' % opn) if opn > 1 else 'Uno sigue con la inscripción abierta. '
        intro += 'Cada torneo enlaza a su ficha oficial para inscribirte.'
    else:
        desc = 'Torneos de golf este fin de semana en %s: qué se juega y dónde inscribirse. Revisado cada mañana.' % place
        intro = ('Este fin de semana (%s) no hay torneos de golf publicados en %s. Abajo tienes los próximos, '
                 'y los de este finde en el resto de España.' % (lbl, place))
    fq = [('¿Qué torneos de golf hay este fin de semana en %s?' % place,
           ('Este fin de semana (%s) hay %s en %s; la lista de arriba los ordena por día.' % (lbl, plural(n, 'torneo', 'torneos'), place))
           if n else 'Este fin de semana no hay ninguno publicado. Más arriba tienes los próximos.'),
          ('¿Todavía me puedo inscribir?',
           'Depende de cada torneo: los que marcan «Inscripción abierta» aún admiten jugadores. El resto ya cerró el plazo '
           'o se inscribe directamente en el club; la ficha oficial lo indica.'),
          ('¿Cada cuánto se actualiza?',
           'Cada mañana se revisan las webs de las federaciones, los clubes y las plataformas de inscripción. El lunes la página '
           'pasa a mostrar el fin de semana siguiente.')]
    faq_html = '<section class="faq"><h2>Preguntas frecuentes</h2>%s</section>' % ''.join(
        '<details><summary>%s</summary><p>%s</p></details>' % (e(q), e(a)) for q, a in fq)
    if n:
        listing = day_groups(ts, by_ccaa)
    else:
        nxt = [t for t in ts_all if t['s'] > WE[1]][:8]
        listing = ('<section class="month"><h2>Próximos torneos en %s</h2><ol class="evs">%s</ol></section>' % (
            e(place), ''.join(event_li(t) for t in nxt))) if nxt else ''
        listing += ('<p class="cta"><a class="btn ghost" href="/%s/%s/">Este finde en toda España</a></p>' % (HUB, FINDE)) if place != 'España' else ''
    page(path, title, desc, 'Torneos de golf este fin de semana en %s' % place, lbl.capitalize(), place, ts,
         crumb_items, extra_nav, counts, current_ccaa, cal=cal, intro=intro, faq_html=faq_html, here=path, listing=listing)
    return bool(n)


def day_groups(ts, by_ccaa=False):
    """Torneos agrupados por día (los de varios días, en el primero que cae en el finde)."""
    out, cur = [], None
    for t in sorted(ts, key=lambda t: (max(t['s'], WE[0]), (t.get('ccaa') or '') if by_ccaa else '', t['n'])):
        k = max(t['s'], WE[0])
        if k != cur:
            if cur:
                out.append('</ol></section>')
            x = d(k)
            out.append('<section class="month"><h2>%s %d de %s</h2><ol class="evs">' % (DIA_LARGO[x.weekday()].capitalize(), x.day, MES[x.month - 1]))
            cur = k
        out.append(event_li(t))
    if cur:
        out.append('</ol></section>')
    return ''.join(out)


def faq(place):
    qs = [
        ('¿Cómo me inscribo en un torneo de golf en %s?' % place,
         'Cada torneo enlaza a su ficha oficial en la federación, el club o la plataforma de inscripción '
         '(NextCaddy, Golf Directo y otras). La inscripción y el pago se hacen allí, Banderín solo te lleva a la página correcta.'),
        ('¿Qué necesito para jugar un torneo?',
         'Normalmente, licencia federativa en vigor y hándicap. Algunos torneos sociales están abiertos a socios '
         'o tienen límites de hándicap, edad o categoría: lo indica la ficha de cada torneo.'),
        ('¿Cada cuánto se actualiza esta lista?',
         'Cada mañana se revisan las webs de las federaciones, los clubes y las plataformas de inscripción, y se comprueban '
         'los enlaces. Aun así, fechas, plazas y precios pueden cambiar entre una revisión y la siguiente.'),
    ]
    return '<section class="faq"><h2>Preguntas frecuentes</h2>%s</section>' % ''.join(
        '<details><summary>%s</summary><p>%s</p></details>' % (e(q), e(a)) for q, a in qs)


def stats_text(ts, place):
    n = len(ts)
    if not n:
        return ('Ahora mismo no hay torneos de golf publicados en %s para los próximos meses. '
                'Las federaciones y los clubes suelen publicar su calendario por temporadas: vuelve a mirar pronto '
                'o consulta las comunidades cercanas.' % place)
    clubs = len({t.get('club') for t in ts if t.get('club')})
    opn = sum(1 for t in ts if is_open(t))
    wk_end = TODAY + dt.timedelta(days=(6 - TODAY.weekday()))
    this_week = sum(1 for t in ts if d(t['s']) <= wk_end)
    txt = ('Hay %s de golf en %s, en %s. ' % (plural(n, 'torneo', 'torneos'), place, plural(clubs, 'club', 'clubes')))
    if opn:
        txt += '%s tienen la inscripción abierta ahora mismo. ' % opn if opn > 1 else 'Uno tiene la inscripción abierta ahora mismo. '
    if this_week:
        txt += 'Esta semana se juegan %s. ' % this_week if this_week > 1 else 'Esta semana se juega uno. '
    return txt + 'Cada torneo enlaza a su ficha oficial para inscribirte.'


def place_lede(ts, place):
    """Párrafo inicial de comunidades y provincias: cifras del día, los próximos torneos y los clubes con más torneos."""
    txt = stats_text(ts, place)
    if not ts:
        return txt
    txt = txt.replace(' Cada torneo enlaza a su ficha oficial para inscribirte.', '')
    fut = [t for t in ts if t['s'] >= ISO]
    if fut:
        d0 = fut[0]['s']
        day = [t for t in fut if t['s'] == d0]
        when = 'Hoy' if d0 == ISO else 'Mañana' if d0 == (TODAY + dt.timedelta(days=1)).isoformat() else 'El %s' % flong(d0)
        names = ['%s%s' % (t['n'], ' en ' + t['club'] if t.get('club') else '') for t in day[:3]]
        if len(day) > 3:
            names.append('%d más' % (len(day) - 3))
        txt += ' %s se %s %s.' % (when, 'juega' if len(day) == 1 else 'juegan', y_list(names))
    c = {}
    for t in ts:
        if t.get('club'):
            c[t['club']] = c.get(t['club'], 0) + 1
    best = [n for n, v in sorted(c.items(), key=lambda x: (-x[1], x[0]))[:3] if v > 1]
    if len(best) > 1:
        txt += ' Los clubes con más torneos son %s.' % y_list(best)
    return txt + ' Cada torneo enlaza a su ficha oficial para inscribirte.'


def y_list(xs):
    return xs[0] if len(xs) == 1 else ', '.join(xs[:-1]) + ' y ' + xs[-1]


def bare(name):
    """«la Comunidad Valenciana» -> «Comunidad Valenciana», para títulos del tipo «Torneos de golf Madrid»."""
    return re.sub(r'^(la|el) ', '', name)


def place_title(name):
    # La búsqueda real es «torneos de golf Madrid» (sin «en»): va en el título; el H1 dice «Torneos de golf en Madrid».
    b = bare(name)
    y = TODAY.year
    return fit('Torneos de golf %s %d: calendario e inscripción | Banderín' % (b, y), 'Torneos de golf %s %d: calendario | Banderín' % (b, y),
               'Torneos de golf %s %d | Banderín' % (b, y), 'Torneos de golf %s | Banderín' % b)


def top_clubs(ts, k=12):
    c = {}
    for t in ts:
        if t.get('club'):
            c[t['club']] = c.get(t['club'], 0) + 1
    best = sorted(c.items(), key=lambda x: (-x[1], x[0]))[:k]
    if len(best) < 2:
        return ''
    return ('<section class="clubs"><h2>Clubes con más torneos</h2><ul>%s</ul></section>' %
            ''.join('<li><b>%s</b><span>%s</span></li>' % (club_link(n), plural(v, 'torneo', 'torneos')) for n, v in best))


def cats(ts):
    c = {}
    for t in ts:
        if t.get('cat'):
            c[t['cat']] = c.get(t['cat'], 0) + 1
    if not c:
        return ''
    return '<ul class="chips" aria-label="Tipos de torneo">%s</ul>' % ''.join(
        '<li>%s <b>%d</b></li>' % (e(k), v) for k, v in sorted(c.items(), key=lambda x: -x[1]))


def page(path, title, desc, h1, eyebrow, place, ts, crumb_items, extra_nav, counts, current_ccaa, alias=None, cal=None, intro=None, faq_html=None, here=None, extra_ld=(), listing=None, robots=None):
    cr_html, cr_ld = crumbs(crumb_items)
    ld = [{'@context': 'https://schema.org', '@type': 'CollectionPage', 'name': title, 'description': desc,
           'url': BASE + path, 'inLanguage': 'es', 'isPartOf': {'@type': 'WebSite', '@id': BASE + '/#web', 'name': 'Banderín', 'url': BASE + '/'},
           'mainEntity': {'@type': 'ItemList', 'numberOfItems': len(ts), 'itemListElement': [
               {'@type': 'ListItem', 'position': i + 1, 'item': event_ld(t)} for i, t in enumerate(ts[:60])]}},
          cr_ld] + list(extra_ld)
    robots = robots or ('index,follow,max-image-preview:large' if ts else 'noindex,follow')
    intro = intro or stats_text(ts, place)
    if alias:
        intro += ' Incluye %s.' % alias
    body = [head(title, desc, path, robots, ld), '<body>', topbar(), '<main>', cr_html,
            '<section class="hero"><p class="eyebrow">%s</p><h1>%s</h1><p class="lede">%s</p>%s'
            '<p class="cta"><a class="btn primary" href="/#lista">Filtrar en el buscador</a>'
            '<a class="btn ghost" href="/#calendario">Ver el calendario</a>%s</p>'
            '<p class="upd">Se actualiza cada mañana.</p></section>' % (e(eyebrow), e(h1), e(intro), cats(ts), cal_link(cal) if ts and cal else ''),
            extra_nav,
            listing if listing is not None else month_groups(ts, here) if ts else '',
            top_clubs(ts) if not here else '', faq_html or faq(place), regions_nav(counts, current_ccaa), '</main>', footer(''), '</body></html>']
    out = SITE / path.strip('/') / 'index.html'
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text('\n'.join(body), encoding='utf-8')


def temp_window(tp):
    """Fechas (ini, fin, kw_ini, kw_fin) de la próxima temporada que aún no ha terminado."""
    def rng(a, b, y):
        x = dt.date(y, *a)
        z = dt.date(y + (1 if b < a else 0), *b)
        return x, z
    for y in (TODAY.year - 1, TODAY.year):
        ini, fin = rng(tp['ini'], tp['fin'], y)
        if fin >= TODAY:
            break
    kin = dt.date(ini.year, *tp['kw_ini'])
    kfin = dt.date(ini.year + (1 if tp['kw_fin'] < tp['kw_ini'] else 0), *tp['kw_fin'])
    return ini, fin, kin, kfin


def temp_ts(tp, ts):
    ini, fin, kin, kfin = temp_window(tp)
    kw = re.compile(tp['kw'], re.I)
    a, b, ka, kb = ini.isoformat(), fin.isoformat(), kin.isoformat(), kfin.isoformat()
    return [t for t in ts if (t['s'] <= b and (t.get('e') or t['s']) >= a)
            or (kw.search(t['n']) and t['s'] <= kb and (t.get('e') or t['s']) >= ka)]


def temp_years(tp):
    ini, fin = temp_window(tp)[:2]
    return str(ini.year) if ini.year == fin.year else '%d-%s' % (ini.year, str(fin.year)[2:])


def season_page(tp, path, place, ts_all, crumb_items, extra_nav, counts, current_ccaa, min_n=MIN_TEMP):
    """Página «Torneos de golf de <temporada> en <lugar>». Devuelve el número de torneos (indexable si >= min_n)."""
    ts = temp_ts(tp, ts_all)
    n = len(ts)
    ini, fin = temp_window(tp)[:2]
    nom, yrs = tp['nombre'], temp_years(tp)
    kw = re.compile(tp['kw'], re.I)
    en = '' if place == 'España' else ' en %s' % place
    title = fit('Torneos de golf de %s %s%s | Banderín' % (nom, yrs, en), 'Torneos de golf de %s%s | Banderín' % (nom, en),
                'Torneos de golf de %s%s' % (nom, en))
    # El rango que se cuenta es el real: los torneos con la fiesta en el nombre pueden caer antes o después de la ventana.
    desde = min([ini.isoformat()] + [max(t['s'], ISO) for t in ts])
    hasta = max([fin.isoformat()] + [t['s'] for t in ts])
    rango = 'del %s al %s' % (flong(desde), flong(hasta))
    if n:
        clubs = len({t.get('club') for t in ts if t.get('club')})
        nk = sum(1 for t in ts if kw.search(t['n']))
        opn = sum(1 for t in ts if is_open(t))
        desc = ('%s de golf en %s %s%s (%s): fechas, clubes e inscripción. Revisado cada mañana.'
                % (plural(n, 'torneo', 'torneos').capitalize(), nom, yrs, en, rango))
        intro = 'En %s %s (%s) hay %s de golf%s, en %s. ' % (nom, yrs, rango, plural(n, 'torneo', 'torneos'), en, plural(clubs, 'club', 'clubes'))
        if nk:
            intro += ('%d llevan la %s en el nombre. ' % (nk, nom)) if nk > 1 else 'Uno lleva la %s en el nombre. ' % nom
        if opn:
            intro += ('%d tienen la inscripción abierta ahora mismo. ' % opn) if opn > 1 else 'Uno tiene la inscripción abierta ahora mismo. '
        intro += 'Cada torneo enlaza a su ficha oficial para inscribirte.'
    else:
        desc = 'Torneos de golf de %s%s: qué se juega %s y dónde inscribirse. Revisado cada mañana.' % (nom, en, rango)
        intro = ('Todavía no hay torneos de %s publicados%s (%s). Los clubes suelen publicarlos unas semanas antes; '
                 'abajo tienes los próximos.' % (nom, en, rango))
    # Días señalados: cuántos torneos caen en cada uno
    marks = []
    for (m, dd), lbl in tp.get('dias', []):
        x = dt.date(ini.year + (1 if (m, dd) < tp['ini'] else 0), m, dd).isoformat()
        k = sum(1 for t in ts if t['s'] <= x <= (t.get('e') or t['s']))
        marks.append((lbl, x, k))
    dias_html = ('<ul class="chips" aria-label="Días señalados">%s</ul>' % ''.join(
        '<li>%s, %s <b>%d</b></li>' % (e(l), e(fday(x)), k) for l, x, k in marks)) if n and marks else ''
    fq = [('¿Qué torneos de golf hay en %s%s?' % (nom, en),
           ('%s %s hay %s%s, %s. La lista de arriba los ordena por fecha.' % (nom, yrs, plural(n, 'torneo', 'torneos'), en, rango))
           if n else 'Todavía no hay ninguno publicado. Vuelve en unos días: la lista se revisa cada mañana.'),
          ('¿Se juega al golf en los días de fiesta?',
           ('Sí, aunque menos. %s.' % '; '.join('%s: %s' % (l, plural(k, 'torneo', 'torneos')) for l, x, k in marks)) if n else
           'Algunos clubes organizan torneos especiales en los festivos; aparecerán aquí en cuanto los publiquen.'),
          ('¿Cómo me inscribo?',
           'Cada torneo enlaza a su ficha oficial en la federación, el club o la plataforma de inscripción. La inscripción y el pago '
           'se hacen allí; muchos torneos de estas fechas son solo para socios, y la ficha lo indica.')]
    faq_html = '<section class="faq"><h2>Preguntas frecuentes</h2>%s</section>' % ''.join(
        '<details><summary>%s</summary><p>%s</p></details>' % (e(q), e(a)) for q, a in fq)
    if n:
        listing = month_groups(ts)
    else:
        nxt = ts_all[:8]
        listing = ('<section class="month"><h2>Próximos torneos%s</h2><ol class="evs">%s</ol></section>' % (
            e(en), ''.join(event_li(t) for t in nxt))) if nxt else ''
    robots = None if n >= min_n else 'noindex,follow'
    page(path, title, desc, 'Torneos de golf de %s%s' % (nom, en), '%s %s' % (nom, yrs), place, ts, crumb_items,
         dias_html + extra_nav, counts, current_ccaa, intro=intro, faq_html=faq_html, listing=listing, robots=robots)
    return n


def temp_link(tp, path, n):
    return '<a class="btn ghost" href="%s%s/">Torneos de %s: %d</a>' % (path, tp['slug'], e(tp['nombre']), n)


def temp_visible(tp):
    """Se enlaza desde las demás páginas 45 días antes de empezar y hasta que termina."""
    ini, fin = temp_window(tp)[:2]
    return ini - dt.timedelta(days=45) <= TODAY <= fin


def cat_ts(cg, ts):
    return [t for t in ts if t.get(cg['campo']) == cg['valor']]


def cat_link(cg, path, n):
    return '<a class="btn ghost" href="%s%s/">%s: %d</a>' % (path, cg['slug'], e(cg['corto']), n)


def cat_page(cg, path, place, ts_all, crumb_items, extra_nav, counts, current_ccaa, min_n=MIN_TEMP):
    """Página «Torneos de golf <categoría> en <lugar>». Devuelve el número de torneos (indexable si >= min_n)."""
    ts = cat_ts(cg, ts_all)
    n = len(ts)
    h = cg['h']
    yr = d(ts[0]['s']).year if ts else TODAY.year
    title = fit('Torneos de golf %s en %s %d | Banderín' % (h, place, yr), 'Torneos de golf %s en %s | Banderín' % (h, place),
                'Torneos de golf %s en %s' % (h, place))
    if n:
        clubs = len({t.get('club') for t in ts if t.get('club')})
        opn = sum(1 for t in ts if is_open(t))
        hasta = max(t['s'] for t in ts)
        nxt = ts[0]
        desc = ('%s de %s en %s hasta %s: fechas, clubes e inscripción. Revisado cada mañana.'
                % (plural(n, 'torneo', 'torneos').capitalize(), cg['golf'], place, '%s de %d' % (MES[d(hasta).month - 1], d(hasta).year)))
        intro = 'En %s hay %s de %s publicados, en %s, hasta el %s de %d. ' % (
            place, plural(n, 'torneo', 'torneos'), cg['golf'], plural(clubs, 'club', 'clubes'), flong(hasta), d(hasta).year)
        intro += 'El próximo: %s, el %s%s. ' % (nxt['n'], flong(max(nxt['s'], ISO)), ' en %s' % nxt['club'] if nxt.get('club') else '')
        if opn:
            intro += ('%d tienen la inscripción abierta ahora mismo. ' % opn) if opn > 1 else 'Uno tiene la inscripción abierta ahora mismo. '
        intro += 'Cada torneo enlaza a su ficha oficial para inscribirte.'
    else:
        desc = 'Torneos de %s en %s: calendario de federaciones y clubes, revisado cada mañana.' % (cg['golf'], place)
        intro = ('Ahora mismo no hay torneos de %s publicados en %s. Abajo tienes los próximos torneos; '
                 'esta página se revisa cada mañana.' % (cg['golf'], place))
    fq = [('¿Qué torneos de %s hay en %s?' % (cg['golf'], place),
           ('Ahora mismo hay %s en %s. La lista de arriba los ordena por fecha.' % (plural(n, 'torneo', 'torneos'), place))
           if n else 'Todavía no hay ninguno publicado. Vuelve en unos días: la lista se revisa cada mañana.'),
          cg['quien'],
          ('¿Cómo me inscribo?',
           'Cada torneo enlaza a su ficha oficial en la federación, el club o la plataforma de inscripción. La inscripción y el pago '
           'se hacen allí; Banderín solo te lleva a la página correcta.')]
    faq_html = '<section class="faq"><h2>Preguntas frecuentes</h2>%s</section>' % ''.join(
        '<details><summary>%s</summary><p>%s</p></details>' % (e(q), e(a)) for q, a in fq)
    if n:
        listing = month_groups(ts)
    else:
        nxt8 = ts_all[:8]
        listing = ('<section class="month"><h2>Próximos torneos en %s</h2><ol class="evs">%s</ol></section>' % (
            e(place), ''.join(event_li(t) for t in nxt8))) if nxt8 else ''
    robots = None if n >= min_n else 'noindex,follow'
    page(path, title, desc, 'Torneos de golf %s en %s' % (h, place), cg['corto'], place, ts, crumb_items,
         extra_nav, counts, current_ccaa, intro=intro, faq_html=faq_html, listing=listing, robots=robots)
    return n


def cal_link(cal):
    kind, name = cal
    web = 'webcal://%s/cal/%s/%s.ics' % (BASE.split('://', 1)[1], kind, slug(name))
    return '<a class="btn ghost" href="%s" title="Se actualiza solo en tu calendario">Suscribirme al calendario</a>' % e(web)


def buscadas(counts, by_p, k=8):
    """Enlaces de la portada a las páginas de lugar que más ve Google (agentes/historico/gsc.json), con el texto que se busca."""
    imp = {}
    try:
        g = json.loads((SITE.parent / 'agentes' / 'historico' / 'gsc.json').read_text(encoding='utf-8'))
        for r in g.get('paginas', []):
            imp[r['url'].replace(BASE, '')] = r.get('impresiones', 0)
    except (OSError, ValueError, KeyError):
        pass
    # Desempate por número de torneos: sin datos de Google salen las comunidades con más torneos
    n = {'/%s/%s/' % (HUB, ccaa_slug(c)): v for c, v in counts.items()}
    n.update({'/%s/%s/%s/' % (HUB, ccaa_slug(c), slug(p)): len(v) for (c, p), v in by_p.items() if c in CCAA and p in CCAA[c][1]})
    best = sorted((x for x in PLACES if n.get(x)), key=lambda x: (-imp.get(x, 0), -n.get(x, 0), x))[:k]
    if not best:
        return ''
    return ('<div class="fregions"><h4>Las más buscadas</h4><nav aria-label="Las más buscadas">%s</nav></div>' %
            ''.join('<a href="%s">Torneos de golf en %s</a>' % (x, e(PLACES[x])) for x in best))


def subnav(title, links):
    if not links:
        return ''
    return '<nav class="subnav" aria-label="%s"><h2>%s</h2><div>%s</div></nav>' % (e(title), e(title), ''.join(links))


def main():
    src = (SITE / 'data.js').read_text(encoding='utf-8')
    T = [t for t in load('TORNEOS', src) if (t.get('e') or t['s']) >= ISO and t.get('n') and t.get('s')]
    T.sort(key=lambda t: (t['s'], t['n']))
    by_c, by_p = {}, {}
    for t in T:
        by_c.setdefault(t.get('ccaa'), []).append(t)
        by_p.setdefault((t.get('ccaa'), t.get('prov')), []).append(t)
    counts = {c: len(by_c.get(c, [])) for c in CCAA}

    # Clubes: se agrupan por su slug (así «El Encín Golf» y «El Encin Golf» son el mismo club)
    grp = {}
    for t in T:
        if t.get('club'):
            grp.setdefault(slug(t['club']), []).append(t)
    # El mismo club escrito de dos formas («Real Club de Golf de Manises» y «Real Club de Golf Manises»): una sola página
    def club_key(sg):
        return '-'.join(w for w in sg.split('-') if w not in ('de', 'del', 'la', 'el', 'los', 'las', 'y', 's', 'a', 'sa'))
    DUP = {}
    por_k = {}
    for sg in sorted(grp, key=lambda x: -len(grp[x])):
        k = club_key(sg)
        if k in por_k:
            grp[por_k[k]] += grp.pop(sg)
            DUP['/%s/club/%s/' % (HUB, sg)] = '/%s/club/%s/' % (HUB, por_k[k])
        else:
            por_k[k] = sg
    CLUBS.clear()
    PLACES.clear()
    for sg, ts in grp.items():
        if not sg or len(ts) < MIN_CLUB:
            continue
        names = {}
        for t in ts:
            names[t['club']] = names.get(t['club'], 0) + 1
        nm = sorted(names.items(), key=lambda x: (-x[1], x[0]))[0][0]
        def top(k):
            c = {}
            for t in ts:
                if t.get(k):
                    c[t[k]] = c.get(t[k], 0) + 1
            return sorted(c.items(), key=lambda x: (-x[1], x[0]))[0][0] if c else ''
        ll = next((t['ll'] for t in ts if t.get('ll')), None)
        CLUBS[sg] = {'name': nm, 'path': '/%s/club/%s/' % (HUB, sg), 'ts': ts, 'city': top('city'), 'prov': top('prov'),
                     'ccaa': top('ccaa'), 'll': ll}

    # Clubes que tuvieron página y ahora tienen menos de MIN_CLUB torneos: conservan su página (antes daban 404)
    HIST = json.loads(HIST_FILE.read_text(encoding='utf-8')) if HIST_FILE.exists() else {'clubs': {}, 'rutas': {}}
    for sg, c in CLUBS.items():
        HIST['clubs'][sg] = {'name': c['name'], 'city': c['city'], 'prov': c['prov'], 'ccaa': c['ccaa']}
    vivos_k = {club_key(sg): c['path'] for sg, c in CLUBS.items()}
    DORM = {}
    for sg, m in HIST['clubs'].items():
        if sg in CLUBS or m.get('ccaa') not in CCAA:
            continue
        path = '/%s/club/%s/' % (HUB, sg)
        if club_key(sg) in vivos_k:
            DUP[path] = vivos_k[club_key(sg)]
        else:
            DORM[sg] = dict(m, path=path, ts=grp.get(sg, []))

    # Dirección de la página de cada torneo (dos torneos con el mismo enlace comparten identificador: solo el primero tiene página)
    TPATH.clear()
    usados = set()
    for t in (T if PAGINAS_TORNEO else []):
        k = tid(t.get('url'))
        if t.get('url') and k not in usados:
            usados.add(k)
            TPATH[t['url']] = '/%s/torneo/%s-%s/' % (HUB, slug(t['n'])[:60].strip('-') or 'torneo', k)

    hub_dir = SITE / HUB
    if hub_dir.exists():
        shutil.rmtree(hub_dir)
    pages = []  # (ruta, indexable)

    # Portada de comunidades
    cards = []
    for c in sorted(CCAA, key=lambda x: -counts[x]):
        if not counts[c]:
            continue
        provs = [p for p in CCAA[c][1] if by_p.get((c, p))]
        cards.append('<li><a href="/%s/%s/"><b>%s</b><span>%s</span></a>%s</li>' % (
            HUB, ccaa_slug(c), e(c), plural(counts[c], 'torneo', 'torneos'),
            ('<p>' + ' - '.join('<a href="/%s/%s/%s/">%s</a>' % (HUB, ccaa_slug(c), slug(p), e(p)) for p in provs) + '</p>') if provs else ''))
    cr_html, cr_ld = crumbs([('Inicio', '/'), ('Torneos de golf por comunidad', '/%s/' % HUB)])
    title = 'Torneos de golf por comunidad y provincia | Banderín'
    desc = ('Elige comunidad o provincia y mira todos sus torneos de golf: %d en España, con fechas, precios e inscripción. '
            'Actualizado cada mañana.' % len(T))
    ld = [{'@context': 'https://schema.org', '@type': 'CollectionPage', 'name': title, 'description': desc,
           'url': '%s/%s/' % (BASE, HUB), 'inLanguage': 'es'}, cr_ld]
    hub = [head(title, desc, '/%s/' % HUB, ld=ld), '<body>', topbar(), '<main>', cr_html,
           '<section class="hero"><p class="eyebrow">Toda España</p><h1>Torneos de golf por comunidad y provincia</h1>'
           '<p class="lede">%s</p><p class="cta"><a class="btn primary" href="/#lista">Abrir el buscador</a></p>'
           '<p class="upd">Se actualiza cada mañana.</p></section>' % (e(stats_text(T, 'España'))),
           '<ul class="cgrid">%s</ul>' % ''.join(cards) + ('<p class="cta"><a class="btn ghost" href="/%s/clubes/">Ver todos los clubes</a></p>' % HUB if CLUBS else ''), faq('España'), '</main>', footer(''), '</body></html>']
    hub_dir.mkdir(parents=True, exist_ok=True)
    (hub_dir / 'index.html').write_text('\n'.join(hub), encoding='utf-8')
    pages.append(('/%s/' % HUB, True))

    we_ccaa = {}  # comunidad -> torneos este finde
    temp_ccaa = {}  # temporada -> {comunidad: torneos}
    cat_ccaa = {}  # categoría -> {comunidad: torneos}
    for c, (short, provs) in CCAA.items():
        ts = by_c.get(c, [])
        cs = ccaa_slug(c)
        path = '/%s/%s/' % (HUB, cs)
        plinks = ['<a href="/%s/%s/%s/">%s <span>%d</span></a>' % (HUB, cs, slug(p), e(p), len(by_p.get((c, p), [])))
                  for p in provs if by_p.get((c, p))]
        n = len(ts)
        title = place_title(short)
        PLACES[path] = short
        desc = ('Calendario de %s de golf en %s: fechas, clubes, precios e inscripción. Revisado cada mañana en federaciones y clubes.'
                % (plural(n, 'torneo', 'torneos'), short)) if n else ('Torneos de golf en %s: calendario de federaciones y clubes, revisado cada mañana.' % short)
        nwe = sum(1 for t in ts if in_weekend(t))
        tlinks = []
        for tp in TEMPORADAS:
            k = len(temp_ts(tp, ts))
            if k >= MIN_TEMP:
                tpath = path + tp['slug'] + '/'
                season_page(tp, tpath, short, ts, [('Inicio', '/'), ('Por comunidad', '/%s/' % HUB), (c, path), (tp['nombre'], tpath)],
                            '<p class="cta"><a class="btn ghost" href="%s">Todos los torneos en %s</a>'
                            '<a class="btn ghost" href="/%s/%s/">%s en toda España</a></p>' % (path, e(short), HUB, tp['slug'], e(tp['nombre'])),
                            counts, c)
                pages.append((tpath, True))
                temp_ccaa.setdefault(tp['slug'], {})[c] = k
                if temp_visible(tp):
                    tlinks.append(temp_link(tp, path, k))
        for cg in CATEGORIAS:
            k = len(cat_ts(cg, ts))
            if k >= MIN_TEMP:
                gpath = path + cg['slug'] + '/'
                otras = [cat_link(o, path, len(cat_ts(o, ts))) for o in CATEGORIAS if o is not cg and len(cat_ts(o, ts)) >= MIN_TEMP]
                cat_page(cg, gpath, short, ts, [('Inicio', '/'), ('Por comunidad', '/%s/' % HUB), (c, path), (cg['corto'], gpath)],
                         '<p class="cta"><a class="btn ghost" href="%s">Todos los torneos en %s</a>'
                         '<a class="btn ghost" href="/%s/%s/">%s en toda España</a>%s</p>' % (
                             path, e(short), HUB, cg['slug'], e(cg['corto']), ''.join(otras)),
                         counts, c)
                pages.append((gpath, True))
                cat_ccaa.setdefault(cg['slug'], {})[c] = k
                tlinks.append(cat_link(cg, path, k))
        page(path, title, desc, 'Torneos de golf en %s' % short, c, short, ts,
             [('Inicio', '/'), ('Por comunidad', '/%s/' % HUB), (c, path)],
             (('<p class="cta">%s%s</p>' % (we_link(path, nwe) if nwe else '', ''.join(tlinks))) if nwe or tlinks else '') + subnav('Por provincia', plinks), counts, c, ALIAS.get(c), ('ccaa', c),
             intro=place_lede(ts, short))
        pages.append((path, bool(n)))
        if n:
            wpath = path + FINDE + '/'
            wlinks = ['<a href="/%s/%s/%s/%s/">%s <span>%d</span></a>' % (HUB, cs, slug(p), FINDE, e(p), k) for p in provs
                      for k in [sum(1 for t in by_p.get((c, p), []) if in_weekend(t))] if k]
            ok = weekend_page(wpath, short, ts, [('Inicio', '/'), ('Por comunidad', '/%s/' % HUB), (c, path), ('Este fin de semana', wpath)],
                              '<p class="cta"><a class="btn ghost" href="%s">Todos los torneos en %s</a></p>' % (path, e(short)) +
                              subnav('Este finde por provincia', wlinks), counts, c, ('ccaa', c))
            pages.append((wpath, ok))
            if ok:
                we_ccaa[c] = nwe
        for p in provs:
            pts = by_p.get((c, p), [])
            ppath = '%s%s/' % (path, slug(p))
            sib = ['<a href="/%s/%s/%s/"%s>%s <span>%d</span></a>' % (HUB, cs, slug(q), ' aria-current="page"' if q == p else '', e(q),
                                                                     len(by_p.get((c, q), []))) for q in provs if by_p.get((c, q))]
            pn = len(pts)
            title = place_title(p)
            PLACES[ppath] = p
            desc = ('Calendario de %s de golf en %s (%s): fechas, clubes, precios e inscripción, revisado cada mañana.'
                    % (plural(pn, 'torneo', 'torneos'), p, c)) if pn else ('Torneos de golf en %s (%s): calendario de federaciones y clubes, revisado cada mañana.' % (p, c))
            pwe = sum(1 for t in pts if in_weekend(t))
            page(ppath, title, desc, 'Torneos de golf en %s' % p, c, p, pts,
                 [('Inicio', '/'), ('Por comunidad', '/%s/' % HUB), (c, path), (p, ppath)],
                 (('<p class="cta">%s</p>' % we_link(ppath, pwe)) if pwe else '') + subnav('Otras provincias de %s' % c, sib),
                 counts, c, ALIAS.get(p), ('prov', p), intro=place_lede(pts, p))
            pages.append((ppath, bool(pn)))
            if pn:
                wpath = ppath + FINDE + '/'
                ok = weekend_page(wpath, p, pts, [('Inicio', '/'), ('Por comunidad', '/%s/' % HUB), (c, path), (p, ppath), ('Este fin de semana', wpath)],
                                  '<p class="cta"><a class="btn ghost" href="%s">Todos los torneos en %s</a>'
                                  '<a class="btn ghost" href="%s%s/">Este finde en %s</a></p>' % (ppath, e(p), path, FINDE, e(short)),
                                  counts, c, ('prov', p))
                pages.append((wpath, ok))

    # Una página por club
    for sg, c in sorted(CLUBS.items()):
        ts, nm, path = c['ts'], c['name'], c['path']
        n = len(ts)
        where = ', '.join(x for x in [c['city'], c['prov']] if x and x != 'Por confirmar')
        ccn = CCAA[c['ccaa']][0] if c['ccaa'] in CCAA else c['ccaa']
        opn = sum(1 for t in ts if is_open(t))
        prices = [t['price'] for t in ts if t.get('price') is not None]
        title = fit('%s: torneos de golf %d | Banderín' % (nm, TODAY.year), '%s: torneos %d | Banderín' % (nm, TODAY.year))
        desc = ('%s de golf en %s%s: fechas, categorías, precios e inscripción. Revisado cada mañana.'
                % (plural(n, 'torneo', 'torneos').capitalize(), nm, ' (%s)' % where if where else ''))
        intro = '%s organiza o acoge %s próximos%s. ' % (nm, plural(n, 'torneo', 'torneos'), ' en %s' % where if where else '')
        if opn:
            intro += ('%d tienen la inscripción abierta ahora mismo. ' % opn) if opn > 1 else 'Uno tiene la inscripción abierta ahora mismo. '
        if prices:
            intro += ('Las inscripciones cuestan entre %s y %s. ' % (eur(min(prices)), eur(max(prices)))) if min(prices) != max(prices) else ('La inscripción cuesta %s. ' % eur(prices[0]))
        intro += 'Cada torneo enlaza a su ficha oficial para inscribirte.'
        pv = c['prov']
        pp = next((('/%s/%s/%s/' % (HUB, ccaa_slug(cc), slug(pv))) for cc, (_, provs) in CCAA.items() if pv in provs and cc == c['ccaa']), None)
        uni = c['ccaa'] in CCAA and not CCAA[c['ccaa']][1]  # comunidad de una sola provincia: su página es la de la provincia
        pv_name = CCAA[c['ccaa']][0] if uni else pv
        crumb = [('Inicio', '/'), ('Por comunidad', '/%s/' % HUB)]
        if c['ccaa'] in CCAA:
            crumb.append((c['ccaa'], '/%s/%s/' % (HUB, ccaa_slug(c['ccaa']))))
        if pp:
            crumb.append((pv, pp))
        crumb.append((nm, path))
        near = sorted([o for o in CLUBS.values() if o is not c and o['prov'] == pv and pv], key=lambda o: -len(o['ts']))[:12]
        sub = subnav('Otros clubes en %s' % pv, ['<a href="%s">%s <span>%d</span></a>' % (o['path'], e(o['name']), len(o['ts'])) for o in near]) if near else ''
        if pp or uni:
            sub = '<p class="cta"><a class="btn ghost" href="%s">Torneos de golf en %s</a></p>' % (
                pp or '/%s/%s/' % (HUB, ccaa_slug(c['ccaa'])), e(pv_name)) + sub
        fq = [('¿Qué torneos de golf hay en %s?' % nm,
               'Ahora mismo hay %s en %s. La lista de arriba se actualiza cada mañana.' % (plural(n, 'torneo', 'torneos'), nm)),
              ('¿Cómo me inscribo en un torneo de %s?' % nm,
               'Cada torneo enlaza a su ficha oficial en el club, la federación o la plataforma de inscripción. La inscripción y el pago '
               'se hacen allí, Banderín solo te lleva a la página correcta.'),
              ('¿Hace falta ser socio para jugar?',
               'Depende del torneo: algunos son abiertos y otros solo para socios. La ficha de cada uno lo indica, y ante la duda '
               'lo más seguro es preguntar al club.')]
        faq_html = '<section class="faq"><h2>Preguntas frecuentes</h2>%s</section>' % ''.join(
            '<details><summary>%s</summary><p>%s</p></details>' % (e(q), e(a)) for q, a in fq)
        gc = {'@context': 'https://schema.org', '@type': 'GolfCourse', 'name': nm, 'url': BASE + path,
              'address': {'@type': 'PostalAddress', 'addressLocality': c['city'], 'addressRegion': pv, 'addressCountry': 'ES'}}
        if c['ll']:
            gc['geo'] = {'@type': 'GeoCoordinates', 'latitude': c['ll'][0], 'longitude': c['ll'][1]}
        page(path, title, desc, 'Torneos de golf en %s' % nm, where or 'Club de golf', nm, ts, crumb, sub, counts, c['ccaa'],
             intro=intro, faq_html=faq_html, here=path, extra_ld=[gc])
        pages.append((path, True))

    # Clubes sin torneos suficientes ahora: página con lo suyo y los próximos de su provincia
    for sg, c in sorted(DORM.items()):
        nm, path, own, pv = c['name'], c['path'], c['ts'], c['prov']
        where = ', '.join(x for x in [c['city'], pv] if x and x != 'Por confirmar')
        uni = not CCAA[c['ccaa']][1]
        pp = '/%s/%s/' % (HUB, ccaa_slug(c['ccaa'])) if uni else ('/%s/%s/%s/' % (HUB, ccaa_slug(c['ccaa']), slug(pv)) if pv in CCAA[c['ccaa']][1] else None)
        pv_name = CCAA[c['ccaa']][0] if uni else pv
        cerca = [t for t in T if (t.get('prov') == pv if not uni else t.get('ccaa') == c['ccaa']) and slug(t.get('club') or '') != sg][:40]
        title = fit('%s: torneos de golf %d | Banderín' % (nm, TODAY.year), '%s: torneos %d | Banderín' % (nm, TODAY.year))
        if own:
            intro = '%s tiene %s próximo%s en Banderín. ' % (nm, plural(len(own), 'torneo', 'torneos'), '' if len(own) == 1 else 's')
        else:
            intro = '%s no tiene torneos publicados ahora mismo. ' % nm
        intro += 'Revisamos su calendario cada mañana%s. ' % ('' if own else ': cuando publique uno, aparecerá aquí')
        if cerca:
            intro += 'Abajo tienes %s los %s próximos en %s.' % ('también' if own else '', plural(len(cerca), 'torneo', 'torneos'), pv_name)
        intro = intro.replace('  ', ' ').strip()
        desc = 'Torneos de golf en %s%s: su calendario y los próximos torneos cerca, con fechas e inscripción. Revisado cada mañana.' % (
            nm, ' (%s)' % where if where else '')
        crumb = [('Inicio', '/'), ('Por comunidad', '/%s/' % HUB), (c['ccaa'], '/%s/%s/' % (HUB, ccaa_slug(c['ccaa'])))]
        if pp and not uni:
            crumb.append((pv, pp))
        crumb.append((nm, path))
        near = sorted([o for o in CLUBS.values() if o['prov'] == pv and pv], key=lambda o: -len(o['ts']))[:12]
        sub = subnav('Clubes con torneos en %s' % pv_name, ['<a href="%s">%s <span>%d</span></a>' % (o['path'], e(o['name']), len(o['ts'])) for o in near]) if near else ''
        if pp:
            sub = '<p class="cta"><a class="btn ghost" href="%s">Torneos de golf en %s</a></p>' % (pp, e(pv_name)) + sub
        listing = (month_groups(own, path) if own else '') + (
            '<section class="near"><h2>Próximos torneos en %s</h2>%s</section>' % (e(pv_name), month_groups(cerca, path)) if cerca else '')
        gc = {'@context': 'https://schema.org', '@type': 'GolfCourse', 'name': nm, 'url': BASE + path,
              'address': {'@type': 'PostalAddress', 'addressLocality': c['city'], 'addressRegion': pv, 'addressCountry': 'ES'}}
        page(path, title, desc, 'Torneos de golf en %s' % nm, where or 'Club de golf', nm, own, crumb, sub, counts, c['ccaa'],
             intro=intro, here=path, extra_ld=[gc], listing=listing, robots='index,follow,max-image-preview:large')
        pages.append((path, True))

    # Una página por torneo (todos los próximos): ficha con datos propios y datos estructurados de evento
    seen_t = set()
    for t in T:
        path = TPATH.get(t.get('url'))
        if not path or path in seen_t:
            continue
        seen_t.add(path)
        cs = CLUBS.get(slug(t.get('club') or ''))
        place = ', '.join(x for x in [t.get('city'), t.get('prov') if t.get('prov') != 'Por confirmar' else None] if x and x != t.get('club'))
        when = flong(t['s']) + (' al ' + flong(t['e']) if t.get('e') and t['e'] != t['s'] else '') + ' de %d' % d(t['s']).year
        title = '%s - %s%s | Banderín' % (t['n'], when, ' - ' + t['club'] if t.get('club') else '')
        parts = [x for x in [t.get('cat'), t.get('mod') if t.get('mod') != 'Sin indicar' else None] if x]
        desc = 'Torneo de golf%s el %s%s%s.%s Consulta fecha, precio e inscripción.' % (
            ' ' + ' - '.join(parts).lower() if parts else '', when, ' en ' + t['club'] if t.get('club') else '', ' (%s)' % place if place else '',
            ' Inscripción: %s.' % eur(t['price']) if t.get('price') is not None else '')
        rows = [('Fecha', when), ('Club', None), ('Lugar', place), ('Categoría', t.get('cat')), ('Género', t.get('sex')),
                ('Modalidad', t.get('mod') if t.get('mod') != 'Sin indicar' else None), ('Formato', t.get('form')), ('Recorrido', t.get('campo')),
                ('Organiza', t.get('via') if t.get('via') and t.get('via') not in ('Club',) else t.get('org')),
                ('Precio', eur(t['price']) if t.get('price') is not None else None),
                ('Abre la inscripción', flong(t['op']) if t.get('op') else None), ('Cierra la inscripción', flong(t['cl']) if t.get('cl') else None),
                ('Plazas', str(t['plazas']) if t.get('plazas') else None)]
        dl = []
        for k, v in rows:
            if k == 'Club':
                if t.get('club'):
                    dl.append('<div><dt>Club</dt><dd>%s</dd></div>' % (('<a href="%s">%s</a>' % (cs['path'], e(t['club']))) if cs else e(t['club'])))
            elif v:
                dl.append('<div><dt>%s</dt><dd>%s</dd></div>' % (e(k), e(v)))
        u = safe_url(t.get('url'))
        btns = ('<a class="btn primary" href="%s" target="_blank" rel="noopener">%s</a>' % (e(u), 'Inscribirse' if is_open(t) else 'Ver la ficha oficial')) if u else ''
        btns += '<a class="btn ghost" href="/#t=%s">Abrir en Banderín</a>' % tid(t['url'])
        pv_path = next((('/%s/%s/%s/' % (HUB, ccaa_slug(cc), slug(t['prov']))) for cc, (_, pr) in CCAA.items() if cc == t.get('ccaa') and t.get('prov') in pr), None)
        crumb = [('Inicio', '/'), ('Por comunidad', '/%s/' % HUB)]
        if t.get('ccaa') in CCAA:
            crumb.append((t['ccaa'], '/%s/%s/' % (HUB, ccaa_slug(t['ccaa']))))
        if pv_path:
            crumb.append((t['prov'], pv_path))
        crumb.append((t['n'], path))
        cr_html, cr_ld = crumbs(crumb)
        more = [x for x in (cs['ts'] if cs else []) if x is not t and x.get('url') != t.get('url')][:8]
        more_html = ('<section class="month"><h2>Más torneos en %s</h2><ol class="evs">%s</ol></section>' % (
            e(t['club']), ''.join(event_li(x, path) for x in more))) if more else ''
        links = []
        if cs:
            links.append('<a href="%s">Todos los torneos de %s</a>' % (cs['path'], e(t['club'])))
        if pv_path:
            links.append('<a href="%s">Torneos de golf en %s</a>' % (pv_path, e(t['prov'])))
        sub = subnav('Sigue explorando', links)
        lede = '%s se juega el %s%s%s. %s' % (t['n'], when, ' en %s' % t['club'] if t.get('club') else '', ' (%s)' % place if place else '',
                                          'La inscripción está abierta ahora mismo.' if is_open(t) else 'Consulta en la ficha oficial cómo inscribirte.')
        ld = [{'@context': 'https://schema.org', **event_ld(t)}, cr_ld]
        body = [head(title, desc, path, ld=ld), '<body>', topbar(), '<main>', cr_html,
                '<section class="hero"><p class="eyebrow">%s</p><h1>%s</h1><p class="lede">%s</p><p class="cta">%s</p>'
                '<p class="upd">Se actualiza cada mañana.</p></section>' % (e(t.get('cat') or 'Torneo de golf'), e(t['n']), e(lede), btns),
                '<section class="month"><h2>Datos del torneo</h2><dl class="facts">%s</dl></section>' % ''.join(dl),
                sub, more_html, regions_nav(counts, t.get('ccaa')), '</main>', footer(''), '</body></html>']
        out = SITE / path.strip('/') / 'index.html'
        out.parent.mkdir(parents=True, exist_ok=True)
        out.write_text('\n'.join(body), encoding='utf-8')
        pages.append((path, True))

    # Este fin de semana en toda España, con enlace a cada comunidad
    wpath = '/%s/%s/' % (HUB, FINDE)
    wl = ['<a href="/%s/%s/%s/">%s <span>%d</span></a>' % (HUB, ccaa_slug(c), FINDE, e(CCAA[c][0].replace('la Comunidad', 'Comunidad').replace('el País', 'País')), k)
          for c, k in sorted(we_ccaa.items(), key=lambda x: -x[1])]
    ok = weekend_page(wpath, 'España', T, [('Inicio', '/'), ('Por comunidad', '/%s/' % HUB), ('Este fin de semana', wpath)],
                      subnav('Este finde por comunidad', wl), counts, None, by_ccaa=True)
    pages.append((wpath, ok))
    nwe_all = sum(1 for t in T if in_weekend(t))
    if nwe_all:
        hp = hub_dir / 'index.html'
        hp.write_text(hp.read_text(encoding='utf-8').replace(
            '<a class="btn primary" href="/#lista">Abrir el buscador</a>',
            '<a class="btn primary" href="/#lista">Abrir el buscador</a>' + we_link('/%s/' % HUB, nwe_all), 1), encoding='utf-8')

    # Temporadas en toda España (Navidad...), con enlace a cada comunidad que tiene la suya
    for tp in TEMPORADAS:
        tpath = '/%s/%s/' % (HUB, tp['slug'])
        tl = ['<a href="/%s/%s/%s/">%s <span>%d</span></a>' % (HUB, ccaa_slug(c), tp['slug'], e(CCAA[c][0].replace('la Comunidad', 'Comunidad').replace('el País', 'País')), k)
              for c, k in sorted(temp_ccaa.get(tp['slug'], {}).items(), key=lambda x: -x[1])]
        k = season_page(tp, tpath, 'España', T, [('Inicio', '/'), ('Por comunidad', '/%s/' % HUB), (tp['nombre'], tpath)],
                        subnav('%s por comunidad' % tp['nombre'], tl), counts, None)
        pages.append((tpath, k >= MIN_TEMP))
        if k >= MIN_TEMP and temp_visible(tp):
            hp = hub_dir / 'index.html'
            hp.write_text(hp.read_text(encoding='utf-8').replace(
                '<a class="btn primary" href="/#lista">Abrir el buscador</a>',
                '<a class="btn primary" href="/#lista">Abrir el buscador</a>' + temp_link(tp, '/%s/' % HUB, k), 1), encoding='utf-8')

    # Categorías en toda España (senior, juvenil, femenino), con enlace a cada comunidad que tiene la suya
    for cg in CATEGORIAS:
        gpath = '/%s/%s/' % (HUB, cg['slug'])
        gl = ['<a href="/%s/%s/%s/">%s <span>%d</span></a>' % (HUB, ccaa_slug(c), cg['slug'], e(CCAA[c][0].replace('la Comunidad', 'Comunidad').replace('el País', 'País')), k)
              for c, k in sorted(cat_ccaa.get(cg['slug'], {}).items(), key=lambda x: -x[1])]
        otras = ''.join(cat_link(o, '/%s/' % HUB, len(cat_ts(o, T))) for o in CATEGORIAS if o is not cg and len(cat_ts(o, T)) >= MIN_TEMP)
        k = cat_page(cg, gpath, 'España', T, [('Inicio', '/'), ('Por comunidad', '/%s/' % HUB), (cg['corto'], gpath)],
                     ('<p class="cta">%s</p>' % otras if otras else '') + subnav('%s por comunidad' % cg['corto'], gl), counts, None)
        pages.append((gpath, k >= MIN_TEMP))
        if k >= MIN_TEMP:
            hp = hub_dir / 'index.html'
            hp.write_text(hp.read_text(encoding='utf-8').replace(
                '<a class="btn primary" href="/#lista">Abrir el buscador</a>',
                '<a class="btn primary" href="/#lista">Abrir el buscador</a>' + cat_link(cg, '/%s/' % HUB, k), 1), encoding='utf-8')

    # Índice de clubes
    if CLUBS:
        by_pv = {}
        for c in CLUBS.values():
            by_pv.setdefault((c['ccaa'], c['prov'] or 'Otras'), []).append(c)
        secs = []
        for (cc, pv), cl in sorted(by_pv.items(), key=lambda x: (slug(x[0][0] or ''), slug(x[0][1]))):
            secs.append('<section class="clubs"><h2>%s</h2><ul>%s</ul></section>' % (e(pv), ''.join(
                '<li><b><a href="%s">%s</a></b><span>%s</span></li>' % (o['path'], e(o['name']), plural(len(o['ts']), 'torneo', 'torneos'))
                for o in sorted(cl, key=lambda o: slug(o['name'])))))
        cpath = '/%s/clubes/' % HUB
        cr_html, cr_ld = crumbs([('Inicio', '/'), ('Por comunidad', '/%s/' % HUB), ('Clubes', cpath)])
        title = 'Clubes de golf con torneos en España | Banderín'
        desc = 'Los %d clubes de golf con torneos próximos en España, por provincia: fechas, precios e inscripción.' % len(CLUBS)
        body = [head(title, desc, cpath, ld=[{'@context': 'https://schema.org', '@type': 'CollectionPage', 'name': title, 'description': desc,
                                              'url': BASE + cpath, 'inLanguage': 'es'}, cr_ld]),
                '<body>', topbar(), '<main>', cr_html,
                '<section class="hero"><p class="eyebrow">Toda España</p><h1>Clubes de golf con torneos</h1>'
                '<p class="lede">%s</p></section>' % e(desc), ''.join(secs), regions_nav(counts), '</main>', footer(''), '</body></html>']
        (hub_dir / 'clubes').mkdir(parents=True, exist_ok=True)
        (hub_dir / 'clubes' / 'index.html').write_text('\n'.join(body), encoding='utf-8')
        pages.append((cpath, True))

    # Portada: enlaces rastreables a cada comunidad y descripción con la cifra del día
    idx = SITE / 'index.html'
    s = idx.read_text(encoding='utf-8')
    links = ''.join('<a href="/%s/%s/">%s</a>' % (HUB, ccaa_slug(c), e(c)) for c in sorted(CCAA, key=slug) if counts[c])
    block = ('<!--seo:links--><div class="fregions"><h4>Torneos por comunidad</h4><nav aria-label="Torneos por comunidad">'
             '<a href="/%s/">Todas las comunidades</a>%s</nav></div>%s<!--/seo:links-->' % (HUB, links, buscadas(counts, by_p)))
    s = re.sub(r'<!--seo:links-->.*?<!--/seo:links-->', lambda m: block, s, flags=re.S)
    hund = max(100, len(T) // 100 * 100)
    desc = ('Torneos de golf abiertos y amateur en España: más de %s de federaciones y clubes en un calendario para '
            'aficionados, con fechas e inscripción. Actualizado cada mañana.' % miles(hund))
    s = re.sub(r'(<meta (?:name="description"|property="og:description"|name="twitter:description") content=")[^"]*(")',
               lambda m: m.group(1) + desc + m.group(2), s)
    s = re.sub(r'<title>[^<]*</title>', lambda m: '<title>%s</title>' % e(TITULO_PORTADA), s, count=1)
    s = re.sub(r'<script type="application/ld\+json">.*?</script>', lambda m: '<script type="application/ld+json">%s</script>'
               % json.dumps(MARCA_LD, ensure_ascii=False).replace('</', '<\\/'), s, count=1, flags=re.S)
    s = versionar(s)
    idx.write_text(s, encoding='utf-8')

    # Portada en inglés: misma aplicación, servida en /en/
    en = s.replace('<html lang="es">', '<html lang="en">', 1)
    en_desc = ('%s: every golf tournament in Spain in one calendar, more than %s from federations and clubs, with dates '
               'and entry links. Updated every morning.' % (MARCA, '{:,}'.format(hund)))
    en = re.sub(r'(<meta (?:name="description"|property="og:description"|name="twitter:description") content=")[^"]*(")',
                lambda m: m.group(1) + en_desc + m.group(2), en)
    en = en.replace('<title>%s</title>' % e(TITULO_PORTADA), '<title>%s</title>' % e(TITULO_PORTADA_EN), 1)
    en = en.replace('<link rel="canonical" href="%s/">' % BASE, '<link rel="canonical" href="%s/en/">' % BASE, 1)
    en = en.replace('<meta property="og:url" content="%s/">' % BASE, '<meta property="og:url" content="%s/en/">' % BASE, 1)
    en = re.sub(r'<meta property="og:title" content="[^"]*">', '<meta property="og:title" content="Every golf tournament in Spain, in one place">', en, count=1)
    en = re.sub(r'<meta name="twitter:title" content="[^"]*">', '<meta name="twitter:title" content="Every golf tournament in Spain, in one place">', en, count=1)
    en = en.replace('<meta property="og:locale" content="es_ES">\n<meta property="og:locale:alternate" content="en_GB">',
                    '<meta property="og:locale" content="en_GB">\n<meta property="og:locale:alternate" content="es_ES">', 1)
    (SITE / 'en').mkdir(exist_ok=True)
    (SITE / 'en' / 'index.html').write_text(en, encoding='utf-8')

    # Páginas que ya no existen: redirección 301 a la más cercana que sí (la aplica functions/_middleware.js)
    vivas = {'/' + str(f.parent.relative_to(SITE)).replace('\\', '/') + '/' for f in hub_dir.rglob('index.html')}
    for pth in vivas:
        if '/club/' not in pth and pth != '/%s/' % HUB:
            HIST['rutas'][pth] = pth.rstrip('/').rsplit('/', 1)[0] + '/'
    red = {}
    for pth, hint in HIST['rutas'].items():
        if pth in vivas:
            continue
        t = hint
        while t not in vivas and t.count('/') > 2:
            t = t.rstrip('/').rsplit('/', 1)[0] + '/'
        red[pth] = t if t in vivas else '/%s/' % HUB
    red.update(DUP)
    (SITE / 'redirecciones.json').write_text(json.dumps(red, ensure_ascii=False, sort_keys=True, separators=(',', ':')) + '\n', encoding='utf-8')
    HIST_FILE.write_text(json.dumps(HIST, ensure_ascii=False, indent=0, sort_keys=True) + '\n', encoding='utf-8')

    # Mapa del sitio: solo páginas con torneos
    urls = [('/', '1.0'), ('/en/', '0.6')] + [(p, '0.8' if p.count('/') <= 3 else '0.7') for p, ok in pages if ok]
    sm = ['<?xml version="1.0" encoding="UTF-8"?>', '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">']
    for p, pr in urls:
        sm.append('  <url><loc>%s%s</loc></url>' % (BASE, p))
    sm.append('</urlset>')
    (SITE / 'sitemap.xml').write_text('\n'.join(sm) + '\n', encoding='utf-8')
    print('seo: %d torneos, %d páginas (%d en el mapa del sitio)' % (len(T), len(pages), len(urls)))


if __name__ == '__main__':
    main()
