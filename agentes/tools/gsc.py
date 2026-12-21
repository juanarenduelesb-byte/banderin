#!/usr/bin/env python3
"""Google Search Console → agentes/historico/gsc.json (lo lee el Centro de control).

Necesita el secreto GSC_CREDENCIALES (JSON de una cuenta de servicio con acceso de lectura
a la propiedad en Search Console) y, opcional, la variable GSC_SITE (por defecto sc-domain:banderin.es).
Sin secreto, sale sin error y no escribe nada.
"""
import base64, datetime as dt, json, os, sys, time, urllib.parse, urllib.request

RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SALIDA = os.path.join(RAIZ, 'agentes/historico/gsc.json')


def b64(b):
    return base64.urlsafe_b64encode(b).rstrip(b'=').decode()


def token(cred):
    from cryptography.hazmat.primitives import hashes, serialization
    from cryptography.hazmat.primitives.asymmetric import padding
    ahora = int(time.time())
    cab = b64(json.dumps({'alg': 'RS256', 'typ': 'JWT'}).encode())
    cuerpo = b64(json.dumps({'iss': cred['client_email'], 'scope': 'https://www.googleapis.com/auth/webmasters.readonly',
                             'aud': 'https://oauth2.googleapis.com/token', 'iat': ahora, 'exp': ahora + 3600}).encode())
    clave = serialization.load_pem_private_key(cred['private_key'].encode(), password=None)
    firma = b64(clave.sign(f'{cab}.{cuerpo}'.encode(), padding.PKCS1v15(), hashes.SHA256()))
    datos = urllib.parse.urlencode({'grant_type': 'urn:ietf:params:oauth:grant-type:jwt-bearer', 'assertion': f'{cab}.{cuerpo}.{firma}'}).encode()
    with urllib.request.urlopen(urllib.request.Request('https://oauth2.googleapis.com/token', data=datos), timeout=30) as r:
        return json.load(r)['access_token']


def consulta(tok, sitio, cuerpo):
    url = 'https://www.googleapis.com/webmasters/v3/sites/' + urllib.parse.quote(sitio, safe='') + '/searchAnalytics/query'
    req = urllib.request.Request(url, data=json.dumps(cuerpo).encode(), headers={'Authorization': 'Bearer ' + tok, 'Content-Type': 'application/json'})
    with urllib.request.urlopen(req, timeout=60) as r:
        return json.load(r).get('rows', [])


def main():
    bruto = os.environ.get('GSC_CREDENCIALES', '').strip()
    if not bruto:
        # ::warning:: hace que GitHub lo muestre en el resumen de la ejecución en vez de salir verde sin decir nada.
        print('::warning::GSC: sin credenciales (secreto GSC_CREDENCIALES); no leo Search Console y gsc.json no se actualiza.')
        return 0
    cred = json.loads(bruto)
    sitio = os.environ.get('GSC_SITE') or 'sc-domain:banderin.es'
    tok = token(cred)
    fin = dt.date.today() - dt.timedelta(days=2)  # Search Console va con 2 días de retraso
    ini = fin - dt.timedelta(days=27)
    base = {'startDate': ini.isoformat(), 'endDate': fin.isoformat()}
    dias = consulta(tok, sitio, dict(base, dimensions=['date'], rowLimit=100))
    busq = consulta(tok, sitio, dict(base, dimensions=['query'], rowLimit=25))
    pags = consulta(tok, sitio, dict(base, dimensions=['page'], rowLimit=15))
    tot = consulta(tok, sitio, dict(base, rowLimit=1))
    r2 = lambda x: round(x, 2)
    out = {
        'actualizado': dt.datetime.utcnow().replace(microsecond=0).isoformat() + 'Z', 'sitio': sitio,
        'desde': ini.isoformat(), 'hasta': fin.isoformat(),
        'total': ({'clics': int(tot[0]['clicks']), 'impresiones': int(tot[0]['impressions']), 'ctr': r2(tot[0]['ctr'] * 100), 'posicion': r2(tot[0]['position'])} if tot else {}),
        'serie': [{'d': x['keys'][0], 'clics': int(x['clicks']), 'impresiones': int(x['impressions'])} for x in dias],
        'busquedas': [{'q': x['keys'][0], 'clics': int(x['clicks']), 'impresiones': int(x['impressions']), 'posicion': r2(x['position'])} for x in busq],
        'paginas': [{'url': x['keys'][0], 'clics': int(x['clicks']), 'impresiones': int(x['impressions'])} for x in pags],
    }
    json.dump(out, open(SALIDA, 'w'), ensure_ascii=False, indent=1)
    print(f"GSC: {out['total'].get('clics', 0)} clics y {out['total'].get('impresiones', 0)} impresiones ({ini} a {fin}).")
    return 0


if __name__ == '__main__':
    sys.exit(main())
