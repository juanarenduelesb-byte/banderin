#!/usr/bin/env python3
"""Lo que el Centro de control debería decir según el repositorio.

Salida JSON (stdout): {"equipo": {agente: {...}}, "banderin": {...}, "archivo": {id: {...}}}
El actualizador lo compara con la base de datos del panel y escribe solo lo que cambió.
Uso: python3 agentes/tools/panel_sync.py
"""
import csv, glob, json, os, subprocess, sys

RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
G = 'https://github.com/juanarenduelesb-byte/banderin/blob/main/'


def fecha_git(ruta):
    r = subprocess.run(['git', '-C', RAIZ, 'log', '-1', '--format=%cs', '--', ruta], capture_output=True, text=True)
    return r.stdout.strip()


def equipo():
    org = json.load(open(os.path.join(RAIZ, 'agentes/org.json')))['agentes']
    out = {}
    for linea in open(os.path.join(RAIZ, 'agentes/historico/registro.jsonl')):
        linea = linea.strip()
        if not linea:
            continue
        try:
            r = json.loads(linea)
        except ValueError:
            continue
        a = r.get('agente')
        if a in org:
            out[a] = {'ultima': r.get('fecha'), 'resultado': r.get('resultado', 'ok'),
                      'resumen': (r.get('resumen') or '')[:420], 'trabajando': False}
    return out


def banderin():
    w = {}
    for r in csv.DictReader(open(os.path.join(RAIZ, 'agentes/historico/metricas.csv'))):
        try:
            w[r['fecha']] = {'fecha': r['fecha'], 'torneos': int(r['torneos']), 'suscriptores': int(r['suscriptores_activos'])}
        except (KeyError, ValueError):
            continue
    return {'serie': [w[k] for k in sorted(w)], 'fuente': 'agentes/historico/metricas.csv'}


def archivo():
    A = {}
    for p in sorted(glob.glob(os.path.join(RAIZ, 'agentes/historico/semanas/*.md'))):
        n = os.path.basename(p)[:-3]
        if n.endswith('-datos'):
            continue
        rel = os.path.relpath(p, RAIZ)
        A['inf-' + n] = {'carpeta': 'Informes/Semanales', 'nombre': 'Informe semanal · semana ' + n.split('W')[-1],
                         'tipo': 'documento', 'url': G + rel, 'fecha': fecha_git(rel), 'fuente': 'Analista'}
    for p in sorted(glob.glob(os.path.join(RAIZ, 'agentes/propuestas/P-*.md'))):
        n = os.path.basename(p)
        rel = os.path.relpath(p, RAIZ)
        A[n[:5]] = {'carpeta': 'Producto/Propuestas', 'nombre': n[:-3].replace('-', ' ', 2).replace('-', ' '),
                    'tipo': 'documento', 'url': G + rel, 'fecha': fecha_git(rel), 'fuente': 'Estratega'}
    for p in sorted(glob.glob(os.path.join(RAIZ, 'marketing/carrusel/piezas/*.json'))):
        n = os.path.basename(p)[:-5]
        rel = os.path.relpath(p, RAIZ)
        A['car-' + n] = {'carpeta': 'Redes/Guiones e ideas', 'nombre': 'Carrusel ' + n[11:].replace('-', ' '),
                         'tipo': 'documento', 'url': G + rel, 'fecha': n[:10], 'fuente': 'Redes', 'desc': 'Guion de las láminas'}
    for p in sorted(glob.glob(os.path.join(RAIZ, 'marketing/plan-*.md'))):
        rel = os.path.relpath(p, RAIZ)
        A['-'.join(os.path.basename(p)[:-3].split('-')[:3])] = {'carpeta': 'Redes/Planes', 'nombre': os.path.basename(p)[:-3].replace('-', ' ').capitalize(),
                                       'tipo': 'documento', 'url': G + rel, 'fecha': fecha_git(rel), 'fuente': 'Dirección'}
    return A


def google():
    p = os.path.join(RAIZ, 'agentes/historico/gsc.json')
    return json.load(open(p)) if os.path.exists(p) else None


if __name__ == '__main__':
    json.dump({'equipo': equipo(), 'banderin': banderin(), 'google': google(), 'archivo': archivo()}, sys.stdout, ensure_ascii=False, indent=1)
