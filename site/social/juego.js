// Banderín Social · Juego en directo dentro de una partida.
// Eliges modalidad (match play, sindicato, skins, mejor bola, Las Vegas…), cada jugador apunta golpes hoyo a hoyo
// desde su móvil y el marcador se calcula solo con el hándicap. Al final: resultado, quién paga, imagen para compartir
// y queda guardado en «Partidas jugadas». Datos en Supabase (db/migracion-2026-11-29-juego.sql); si la tabla aún no
// existe, funciona en este móvil y lo dice. Sin cuenta solo se ve la demo (#juego/demo) o un enlace en directo.
(() => {
'use strict';
let C = null; // contexto de social.js: SB, ME, esc, toast, q, isMissing, share, backBtn, partida
const esc = s => String(s ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const PAR72 = [4, 5, 3, 4, 4, 3, 5, 4, 4, 4, 3, 5, 4, 4, 3, 4, 5, 4];
const SI72 = [7, 3, 15, 1, 11, 17, 5, 9, 13, 8, 16, 4, 2, 12, 18, 6, 10, 14];
const COL = ['#1F6B45', '#B8862B', '#2F5E8C', '#B3412E'];
const F = [
  { id: 'solo', n: 'Solo', g: 'Tú solo', np: [1], allow: 1, d: 'Tu tarjeta de siempre: cuenta a la vez tus puntos Stableford y tu Medal (golpes netos y brutos).' },
  { id: 'match', n: 'Match play', g: '1 contra 1', np: [2], allow: 1, rel: 1, d: 'Hoyo a hoyo. El de más hándicap recibe la diferencia en los hoyos más difíciles.' },
  { id: 'nassau', n: 'Nassau', g: '1 contra 1', np: [2, 4], allow: 1, rel: 1, d: 'Tres apuestas en una: la ida, la vuelta y el total, por hoyos. Con 4, por parejas a mejor bola.' },
  { id: 'sindicato', n: 'Sindicato', g: 'Entre 3', np: [3], allow: 1, rel: 1, d: 'Cada hoyo reparte 6 puntos: 4-2-0; empate arriba 3-3-0; ganador y empate detrás 4-1-1; los tres iguales, 2-2-2.' },
  { id: 'stableford', n: 'Stableford', g: 'Cada uno por su cuenta', np: [2, 3, 4], allow: .95, d: 'Puntos por hoyo según tu neto: par 2, birdie 3, bogey 1. Gana quien más sume.' },
  { id: 'medal', n: 'Medal', g: 'Cada uno por su cuenta', np: [2, 3, 4], allow: .95, d: 'Gana quien menos golpes netos haga en los 18 hoyos.' },
  { id: 'skins', n: 'Skins', g: 'Cada uno por su cuenta', np: [2, 3, 4], allow: 1, rel: 1, d: 'Cada hoyo vale un skin. Si hay empate se acumula al siguiente: el 18 puede valer una fortuna.' },
  { id: 'mejorbola', n: 'Mejor bola', g: '2 contra 2', np: [4], team: 1, allow: .9, rel: 1, d: 'Cuenta el mejor neto de cada pareja y se juega por hoyos.' },
  { id: 'fbstable', n: 'Stableford por parejas', g: '2 contra 2', np: [4], team: 1, allow: .85, d: 'En cada hoyo cuentan los puntos del mejor de la pareja.' },
  { id: 'mejorpeor', n: 'Mejor y peor', g: '2 contra 2', np: [4], team: 1, allow: .9, rel: 1, d: 'Dos puntos por hoyo: uno entre las mejores bolas y otro entre las peores.' },
  { id: 'sumamejor', n: 'Suma y mejor', g: '2 contra 2', np: [4], team: 1, allow: .9, rel: 1, d: 'Dos puntos por hoyo: la mejor bola y la suma de la pareja.' },
  { id: 'vegas', n: 'Las Vegas', g: '2 contra 2', np: [4], team: 1, allow: .9, rel: 1, d: 'Cada pareja junta sus golpes en un número (4 y 5 = 45). La diferencia son puntos. Con birdie, al rival se le da la vuelta: 54.' },
  { id: 'sixes', n: 'Sixes', g: '2 contra 2', np: [4], allow: .9, rel: 1, d: 'Mejor bola cambiando de pareja cada 6 hoyos: todos juegan con todos. Cada tramo ganado es un punto.' }
];
const BARRAS = [['Negras', '#1d1d1b'], ['Blancas', '#f4f1e8'], ['Amarillas', '#e6c229'], ['Azules', '#2f5e8c'], ['Rojas', '#b3412e'], ['Naranjas', '#e07b39'], ['Verdes', '#1f6b45']];
const bCol = b => (BARRAS.find(x => b && String(b).toLowerCase().startsWith(x[0].toLowerCase())) || [0, '#8a958e'])[1];
const barrasCampo = () => (G.campo && G.campo.barras && G.campo.barras.length ? G.campo.barras : null); // [[nombre, slope, VC, par]]
function chDe(p) { // hándicap de campo: índice × slope / 113 + (VC − par) (Reglas de Hándicap)
  const B = barrasCampo(); if (!B || p.i == null || p.i === '' || !p.b) return null;
  const x = B.find(b => b[0] === p.b); if (!x || !x[1] || x[2] == null) return null;
  return Math.round(+p.i * x[1] / 113 + (x[2] - (x[3] || G.par.reduce((a, c) => a + c, 0))));
}
const STK = ['Las cañas', 'La comida', 'Un café', 'Honor y gloria', '1 € por punto'];

// ───────── Motor: G = { f, p:[{n,h,p}], par[], si[], sc:[[18]], juegan } ─────────
let G = null;
const fmt = () => F.find(x => x.id === G.f) || F.find(x => x.id === 'stableford');
const N = () => G.p.length;
const ph = i => Math.round((+G.p[i].h || 0) * fmt().allow);
function strokes(i) { if (!fmt().rel) return ph(i); let m = Infinity; for (let k = 0; k < N(); k++) m = Math.min(m, ph(k)); return ph(i) - m; }
const rec = (T, h) => T <= 0 ? 0 : Math.floor(T / 18) + (G.si[h] <= T % 18 ? 1 : 0);
const g = (i, h) => G.sc[i] ? G.sc[i][h] : null;
const net = (i, h) => g(i, h) == null ? null : g(i, h) - rec(strokes(i), h);
const pts = (i, h) => net(i, h) == null ? null : Math.max(0, 2 + G.par[h] - net(i, h));
const done = h => G.p.every((_, i) => g(i, h) != null);
const teams = () => [G.p.map((_, i) => i).filter(i => !G.p[i].p), G.p.map((_, i) => i).filter(i => G.p[i].p)];
const tname = a => a.map(i => G.p[i].n).join(' y ');
const best = (a, h, fn) => Math.min(...a.map(i => fn(i, h)));
const worst = (a, h, fn) => Math.max(...a.map(i => fn(i, h)));
const gana = n => / y /.test(n) ? 'ganan' : 'gana';
const sgn = (a, b) => a < b ? 1 : a > b ? -1 : 0;
const half = x => String(x).replace('.5', '½');
function mstat(r, nA, nB, len) {
  let d = 0, pl = 0; r.forEach(x => { if (x != null) { d += x; pl++ } }); const rem = len - pl, a = Math.abs(d), L = d > 0 ? nA : nB;
  if (!pl) return { t: 'Sin empezar', d, fin: false, pl }; if (d === 0) return { t: rem ? 'Empatados' : 'Empate', d, fin: !rem, pl };
  if (a > rem) return { t: L + ' ' + gana(L) + ' ' + (rem ? a + '&' + rem : a + ' arriba'), d, fin: true, pl };
  return { t: L + ' ' + a + ' arriba' + (a === rem ? ' · dormie' : ''), d, fin: false, pl };
}
function calc() {
  const f = fmt(), n = N(), H = [...Array(18).keys()], notes = Array(18).fill(''); let rows = [], line = '', segs = null, fin = H.every(done);
  const indiv = (vals, hi, fv) => G.p.map((p, i) => ({ n: p.n, c: COL[i], v: vals[i], s: 'Juega con ' + strokes(i) + ' golpes' })).sort((a, b) => hi ? b.v - a.v : a.v - b.v).map(r => Object.assign(r, { txt: fv(r.v) }));
  const tieTop = () => rows[1] && rows[1].v === rows[0].v;
  if (f.id === 'solo') {
    // Un jugador: Stableford (puntos) y Medal (neto respecto al par y golpes brutos).
    const jug = H.filter(h => g(0, h) != null), ptsT = jug.reduce((s, h) => s + (pts(0, h) || 0), 0);
    const netoPar = jug.reduce((s, h) => s + (net(0, h) - G.par[h]), 0), bruto = jug.reduce((s, h) => s + g(0, h), 0);
    const medal = netoPar > 0 ? '+' + netoPar : netoPar === 0 ? 'Par' : '−' + Math.abs(netoPar);
    rows = [{ n: G.p[0].n, c: COL[0], v: ptsT, s: 'Medal ' + medal + ' neto · ' + bruto + ' golpes · juega con ' + strokes(0), txt: ptsT + ' pts' }];
    line = !jug.length ? 'Sin empezar' : ptsT + (ptsT === 1 ? ' punto' : ' puntos') + ' · Medal ' + medal + ' neto (' + bruto + ' golpes)' + (jug.length < 18 ? ' en ' + jug.length + ' hoyos' : '');
    H.forEach(h => { if (done(h)) notes[h] = 'Neto ' + net(0, h) + ' · ' + pts(0, h) + ' pts'; });
  } else if (f.id === 'stableford' || f.id === 'medal') {
    const v = G.p.map((_, i) => H.reduce((s, h) => s + (f.id === 'stableford' ? (pts(i, h) || 0) : (net(i, h) == null ? 0 : net(i, h) - G.par[h])), 0));
    rows = indiv(v, f.id === 'stableford', x => f.id === 'stableford' ? x + ' pts' : (x > 0 ? '+' + x : x === 0 ? 'Par' : '−' + Math.abs(x)));
    line = tieTop() ? rows[0].n + ' y ' + rows[1].n + ' empatan con ' + rows[0].txt : rows[0].n + ' manda con ' + rows[0].txt;
    H.forEach(h => { if (done(h) && f.id === 'stableford') notes[h] = G.p.map((p, i) => p.n + ' ' + pts(i, h)).join(' · ') });
  } else if (f.id === 'skins') {
    const w = Array(n).fill(0); let carry = 0;
    H.forEach(h => { if (!done(h)) return; const v = G.p.map((_, i) => net(i, h)), m = Math.min(...v), who = v.map((x, i) => x === m ? i : -1).filter(i => i >= 0);
      if (who.length === 1) { w[who[0]] += 1 + carry; notes[h] = G.p[who[0]].n + ' se lleva ' + (1 + carry) + (carry ? ' skins' : ' skin'); carry = 0 } else { carry++; notes[h] = 'Empate: el skin se acumula (' + (carry + 1) + ' en juego)' } });
    rows = indiv(w, 1, x => x + (x === 1 ? ' skin' : ' skins')); line = carry ? (carry + 1) + ' skins en juego en el próximo hoyo' : tieTop() ? 'Empate a ' + rows[0].v + ' skins' : rows[0].n + ' lleva más skins';
  } else if (f.id === 'sindicato') {
    const w = [0, 0, 0];
    H.forEach(h => { if (!done(h)) return; const v = [0, 1, 2].map(i => net(i, h)), o = [0, 1, 2].sort((a, b) => v[a] - v[b]), p = [0, 0, 0], [a, b, c] = o;
      if (v[a] === v[c]) { p[a] = p[b] = p[c] = 2 } else if (v[a] === v[b]) { p[a] = p[b] = 3 } else if (v[b] === v[c]) { p[a] = 4; p[b] = p[c] = 1 } else { p[a] = 4; p[b] = 2 }
      p.forEach((x, i) => w[i] += x); notes[h] = G.p.map((q, i) => q.n + ' ' + p[i]).join(' · ') });
    rows = indiv(w, 1, x => x + ' pts'); line = tieTop() ? rows[0].n + ' y ' + rows[1].n + ' empatan a ' + rows[0].v : rows[0].n + ' manda con ' + rows[0].v + ' puntos';
  } else if (f.id === 'match') {
    const r = H.map(h => done(h) ? sgn(net(0, h), net(1, h)) : null), st = mstat(r, G.p[0].n, G.p[1].n, 18);
    H.forEach(h => { if (r[h] != null) notes[h] = r[h] ? G.p[r[h] > 0 ? 0 : 1].n + ' gana el hoyo' : 'Hoyo empatado' });
    line = st.t; fin = fin || st.fin;
    rows = [0, 1].map(i => ({ n: G.p[i].n, c: COL[i], v: (i ? -1 : 1) * st.d, txt: st.d === 0 ? 'AS' : ((i ? -1 : 1) * st.d > 0 ? '+' : '−') + Math.abs(st.d), s: 'Recibe ' + strokes(i) + ' golpes' })).sort((a, b) => b.v - a.v);
  } else if (f.id === 'nassau' || f.id === 'mejorbola' || f.id === 'sixes') {
    const side = (A, B, h) => done(h) ? sgn(best(A, h, net), best(B, h, net)) : null;
    if (f.id === 'sixes') {
      const pr = [[[0, 1], [2, 3]], [[0, 2], [1, 3]], [[0, 3], [1, 2]]], w = [0, 0, 0, 0];
      segs = pr.map(([A, B], k) => { const hs = H.slice(k * 6, k * 6 + 6), r = hs.map(h => side(A, B, h)), st = mstat(r, tname(A), tname(B), 6);
        hs.forEach((h, j) => { if (r[j] != null) notes[h] = r[j] ? tname(r[j] > 0 ? A : B) + ' ganan el hoyo' : 'Hoyo empatado' });
        if (st.pl === 6 || st.fin) { if (st.d > 0) A.forEach(i => w[i]++); else if (st.d < 0) B.forEach(i => w[i]++); else[...A, ...B].forEach(i => w[i] += .5) }
        return { k: 'Hoyos ' + (k * 6 + 1) + '–' + (k * 6 + 6), a: tname(A) + ' contra ' + tname(B), t: st.t }; });
      rows = indiv(w, 1, x => half(x) + ' pts'); line = tieTop() ? 'Empate arriba a ' + half(rows[0].v) + (rows[0].v === 1 ? ' punto' : ' puntos') : rows[0].n + ' manda en Sixes';
    } else {
      const two = N() === 2, A = two ? [0] : teams()[0], B = two ? [1] : teams()[1], nA = tname(A), nB = tname(B), r = H.map(h => side(A, B, h));
      H.forEach(h => { if (r[h] != null) notes[h] = r[h] ? (r[h] > 0 ? nA : nB) + ' ' + (two ? 'gana' : 'ganan') + ' el hoyo' : 'Hoyo empatado' });
      if (f.id === 'mejorbola') { const st = mstat(r, nA, nB, 18); line = st.t; fin = fin || st.fin;
        rows = [[A, nA, 0], [B, nB, 1]].map(([T, nm, k]) => ({ n: nm, c: COL[k], team: 1, v: (k ? -1 : 1) * st.d, txt: st.d === 0 ? 'AS' : ((k ? -1 : 1) * st.d > 0 ? '+' : '−') + Math.abs(st.d), s: T.map(i => G.p[i].n + ' ' + strokes(i)).join(' · ') + ' golpes' })).sort((a, b) => b.v - a.v); }
      else { const m = [[0, 9, 'Ida'], [9, 18, 'Vuelta'], [0, 18, 'Total']].map(([a, b, k]) => { const st = mstat(r.slice(a, b), nA, nB, b - a); return { k, t: st.t, d: st.d, ok: st.fin || st.pl === b - a } });
        const s = [0, 0]; m.forEach(x => { if (!x.ok) return; if (x.d > 0) s[0]++; else if (x.d < 0) s[1]++; else { s[0] += .5; s[1] += .5 } });
        segs = m.map(x => ({ k: x.k, a: '', t: x.t })); line = 'Ida: ' + m[0].t + ' · Vuelta: ' + m[1].t;
        rows = [[nA, 0], [nB, 1]].map(([nm, k]) => ({ n: nm, c: COL[k], v: s[k], txt: half(s[k]) + ' de 3', s: 'Apuestas ganadas' })).sort((a, b) => b.v - a.v); }
    }
  } else {
    const [A, B] = teams(), nA = tname(A), nB = tname(B), s = [0, 0];
    H.forEach(h => { if (!done(h)) return;
      if (f.id === 'fbstable') { const a = -best(A, h, (i, h) => -pts(i, h)), b = -best(B, h, (i, h) => -pts(i, h)); s[0] += a; s[1] += b; notes[h] = nA + ' ' + a + ' · ' + nB + ' ' + b; return }
      if (f.id === 'vegas') { const num = (T, flip) => { const v = T.map(i => net(i, h)).sort((x, y) => x - y), lo = v[0], hi = v[1]; return flip || hi >= 10 ? +(String(hi) + String(lo)) : +(String(lo) + String(hi)) };
        const bA = A.some(i => net(i, h) < G.par[h]), bB = B.some(i => net(i, h) < G.par[h]), x = num(A, bB && !bA), y = num(B, bA && !bB), d = Math.abs(x - y); if (x < y) s[0] += d; else if (y < x) s[1] += d;
        notes[h] = nA + ' ' + x + ' · ' + nB + ' ' + y + (d ? ' → ' + d + ' pts para ' + (x < y ? nA : nB) : ' → empate'); return }
      const r1 = sgn(best(A, h, net), best(B, h, net));
      const r2 = f.id === 'mejorpeor' ? sgn(worst(A, h, net), worst(B, h, net)) : sgn(A.reduce((t, i) => t + net(i, h), 0), B.reduce((t, i) => t + net(i, h), 0));
      [r1, r2].forEach(r => { if (r > 0) s[0]++; else if (r < 0) s[1]++ });
      notes[h] = 'Mejor: ' + (r1 ? (r1 > 0 ? nA : nB) : 'empate') + ' · ' + (f.id === 'mejorpeor' ? 'Peor: ' : 'Suma: ') + (r2 ? (r2 > 0 ? nA : nB) : 'empate'); });
    rows = [[A, nA, 0], [B, nB, 1]].map(([T, nm, k]) => ({ n: nm, c: COL[k], team: 1, v: s[k], txt: s[k] + ' pts', s: T.map(i => G.p[i].n + ' ' + strokes(i)).join(' · ') + ' golpes' })).sort((a, b) => b.v - a.v);
    line = rows[0].v === rows[1].v ? 'Empatados a ' + rows[0].v : rows[0].n + ' ' + gana(rows[0].n) + ' por ' + (rows[0].v - rows[1].v);
  }
  return { rows, line, notes, segs, fin };
}
const jugados = () => [...Array(18).keys()].filter(done).length;
function resultadoTxt() { const c = calc(), w = c.rows[0], tie = c.rows[1] && c.rows[1].v === w.v; if (fmt().id === 'solo') return 'Solo · ' + w.n + ' · ' + c.line; return fmt().n + ' · ' + (tie ? 'Empate' : w.n + ' ' + gana(w.n)) + ' · ' + c.line; }

// ───────── Estilos ─────────
const CSS = `.bj{--p3:#8A6400;--p3b:rgba(250,200,68,.24);--p5:#B3141C;--p5b:rgba(212,31,40,.12);--p4b:color-mix(in srgb,var(--ink) 8%,transparent)}
@media (prefers-color-scheme:dark){.bj{--p3:#FAC844;--p5:#FF6B70}}
.bj .bseg{display:flex;gap:4px;border-radius:999px;padding:4px;margin:10px 0 12px;overflow-x:auto}
.bj .bseg button{flex:1 0 auto;border:0;background:none;border-radius:999px;padding:9px 14px;font:inherit;font-weight:600;font-size:14px;color:var(--muted);cursor:pointer;white-space:nowrap}
.bj .bseg button.on{background:var(--card);color:var(--ink);box-shadow:0 1px 3px rgba(0,0,0,.12)}
.bj .bhead{margin:8px 2px 4px}.bj .bhead h1{font-size:clamp(28px,6vw,40px);line-height:1.05;margin:6px 0 0;color:var(--on-page)}.bj .bhead div div{color:var(--on-page-m,var(--muted))!important}
@media (max-width:700px){.bj{padding-bottom:96px}}
.bj .hole{display:flex;align-items:center;gap:14px}
.bj .hnum{font-size:54px;font-weight:700;letter-spacing:-.04em;line-height:1;font-variant-numeric:tabular-nums;min-width:58px}
.bj .hmeta{flex:1;min-width:0}.bj .hmeta b{font-size:17px}.bj .hmeta span{display:block;color:var(--muted);font-size:14px}
.bj .ib{width:44px;height:44px;border-radius:14px;border:1px solid var(--hair);background:var(--card);color:var(--ink);font-size:20px;cursor:pointer;display:grid;place-items:center}
.bj .ib:disabled{opacity:.35}
.bj .bstrip{display:grid;grid-template-columns:repeat(18,minmax(0,1fr));gap:3px;margin:14px 0 2px}
.bj .bstrip button{height:26px;border:0;border-radius:7px;background:var(--tint);font:inherit;font-size:11px;font-weight:600;color:var(--muted);padding:0;cursor:pointer;opacity:.7}
.bj .bstrip button.d{opacity:1;color:var(--accent)}.bj .bstrip button.c{outline:2px solid var(--accent);outline-offset:1px;opacity:1;color:var(--ink)}
.bj .pl{display:grid;grid-template-columns:minmax(0,1fr) auto;align-items:center;gap:10px;padding:12px 0;border-top:1px solid var(--hair)}
.bj .bwho{display:flex;align-items:center;gap:10px;min-width:0}.bj .bwho b{display:block;font-size:16px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}.bj .bwho small{color:var(--muted);font-size:12.5px}
.bj .bav{width:36px;height:36px;border-radius:12px;display:grid;place-items:center;color:#fff;font-weight:700;font-size:14px;flex:none}
.bj .dots{color:var(--accent);letter-spacing:2px}
.bj .step{display:flex;align-items:center;gap:6px}
.bj .step button{width:44px;height:44px;border-radius:14px;border:1px solid var(--hair);background:var(--tint);color:var(--ink);font-size:22px;cursor:pointer}
.bj .v{width:52px;height:52px;border-radius:16px;display:grid;place-items:center;font-size:24px;font-weight:700;font-variant-numeric:tabular-nums;background:var(--tint)}
.bj .v.e{color:var(--muted);font-weight:500;opacity:.7}.bj .v.r-eagle{background:#E9C77E;color:#2A1E00}.bj .v.r-birdie{background:var(--accent);color:var(--on-accent)}.bj .v.r-par{background:var(--p4b)}.bj .v.r-bogey{background:var(--p5b);color:var(--p5)}.bj .v.r-dbl{background:var(--p5);color:#fff}
.bj .res{font-size:12px;color:var(--muted);text-align:center;margin-top:2px;min-height:15px}
.bj .blive{display:flex;align-items:center;gap:8px;font-size:13px;font-weight:700;color:var(--crit)}
.bj .blive i{width:8px;height:8px;border-radius:50%;background:var(--crit);animation:bjp 1.6s infinite}@keyframes bjp{50%{opacity:.25}}@media (prefers-reduced-motion:reduce){.bj .blive i{animation:none}}
.bj .bstat{font-size:clamp(22px,3vw,28px);font-weight:700;letter-spacing:-.02em;line-height:1.15;margin:6px 0 4px}
.bj .bsub{color:var(--muted);font-size:14px;margin:0 0 10px}
.bj .brow{display:grid;grid-template-columns:22px minmax(0,1fr) auto;align-items:center;gap:10px;padding:10px 0;border-top:1px solid var(--hair)}
.bj .brow .pos{font-weight:700;color:var(--muted)}.bj .brow .val{font-size:20px;font-weight:700;font-variant-numeric:tabular-nums;white-space:nowrap}.bj .brow.lead .val{color:var(--accent)}
.bj .brow small{display:block;color:var(--muted);font-size:12.5px}
.bj .bbar{height:6px;border-radius:6px;background:var(--tint);margin-top:6px;overflow:hidden}.bj .bbar i{display:block;height:100%;border-radius:6px}
.bj .bnote{margin-top:12px;background:var(--tint);border-radius:14px;padding:10px 12px;font-size:14px}.bj .bnote b{color:var(--accent)}
.bj .bsegs{display:grid;grid-template-columns:repeat(auto-fit,minmax(9em,1fr));gap:8px;margin-top:10px}.bj .bsegs div{background:var(--tint);border-radius:14px;padding:10px 12px;font-size:13px}.bj .bsegs b{display:block;font-size:15px}
.bj .grp{margin:14px 2px 6px;font-size:13px;font-weight:700;color:var(--muted)}
.bj .fmts{display:grid;grid-template-columns:repeat(auto-fill,minmax(220px,1fr));gap:8px}
.bj .fmt{text-align:left;border:1px solid var(--hair);background:var(--glass2);color:var(--ink);border-radius:18px;padding:12px 14px;display:flex;flex-direction:column;gap:4px;font:inherit;cursor:pointer}
.bj .fmt b{font-size:16px}.bj .fmt span{font-size:13.5px;color:var(--muted);line-height:1.35}.bj .fmt em{font-style:normal;font-size:12px;font-weight:700;color:var(--accent)}
.bj .fmt.on{border-color:var(--accent);box-shadow:inset 0 0 0 1px var(--accent);background:var(--tint)}.bj .fmt:disabled{opacity:.45;cursor:not-allowed}
.bj .prow{display:grid;grid-template-columns:auto minmax(0,1fr) 70px 44px;gap:8px;align-items:center;padding:8px 0;border-top:1px solid var(--hair)}
.bj .prow .in{height:44px}
.bj .pbar{grid-column:2/-1;display:grid;grid-template-columns:auto minmax(0,1fr) 84px;gap:8px;align-items:center;margin-top:-2px}.bj .pbar .in{height:38px;font-size:14px}.bj .pbar small{grid-column:1/-1;font-size:12px;color:var(--muted)}
.bj .bdot{width:14px;height:14px;border-radius:50%;box-shadow:0 0 0 1px var(--hair)}
.bj .bchips{display:flex;flex-wrap:wrap;gap:6px;margin-top:6px}.bj .bchips span{display:inline-flex;align-items:center;gap:6px;font-size:12.5px;border:1px solid var(--hair);border-radius:999px;padding:3px 9px;color:var(--ink)}.bj .bchips i{display:inline-block;width:10px;height:10px;border-radius:50%;box-shadow:0 0 0 1px var(--hair)}
.bj .team{grid-column:2/5;justify-self:start;border:0;border-radius:999px;padding:6px 12px;font:inherit;font-weight:700;font-size:13px;color:#fff;cursor:pointer}
.bj .chips{display:flex;flex-wrap:wrap;gap:6px;margin-bottom:8px}.bj .chips button{border:1px solid var(--hair);background:var(--glass2);color:var(--ink);border-radius:999px;padding:8px 12px;font:inherit;font-size:14px;cursor:pointer}.bj .chips button.on{background:var(--accent);color:var(--on-accent);border-color:var(--accent)}
.bj .tjcur{border:1px solid var(--hair);border-radius:14px;padding:10px 12px;margin:4px 0 8px;background:var(--glass2)}.bj .tjcur b{display:block;font-size:15px}.bj .tjcur span{display:block;font-size:13px;color:var(--muted)}.bj .tjcur em{display:block;font-style:normal;font-size:13px;color:var(--p5);margin-top:4px}.bj .tjcur em.ok{color:var(--muted)}
.bj .tjres{display:grid;gap:6px;margin-top:6px}.bj .tjres button{text-align:left;border:1px solid var(--hair);background:var(--glass2);color:var(--ink);border-radius:12px;padding:9px 12px;font:inherit;cursor:pointer}.bj .tjres button b{display:block;font-size:14px}.bj .tjres button span{font-size:12.5px;color:var(--muted)}
.bj .tjsrc{font-size:12px;color:var(--muted);margin:8px 2px 0}
.bj .pars{display:grid;grid-template-columns:repeat(9,minmax(0,1fr));gap:4px;margin:6px 0}
.bj .pars button{height:36px;border-radius:50%;border:0;font:inherit;font-weight:700;font-size:13px;cursor:pointer;background:var(--p4b);color:var(--ink)}
.bj .pars button.p3{background:var(--p3b);color:var(--p3)}.bj .pars button.p5{background:var(--p5b);color:var(--p5)}
.bj .sis{display:grid;grid-template-columns:repeat(9,minmax(0,1fr));gap:4px}.bj .sis input{height:36px;border-radius:10px;border:1px solid var(--hair);background:var(--glass2);color:var(--ink);text-align:center;font:inherit;font-size:14px;padding:0}
.bj .scroll{overflow-x:auto;-webkit-overflow-scrolling:touch}
.bj table.sc{border-collapse:separate;border-spacing:0;width:100%;min-width:500px;font-variant-numeric:tabular-nums;font-size:14px}
.bj .sc th,.bj .sc td{text-align:center;padding:5px 2px;border-bottom:1px solid var(--hair);height:38px}
.bj .sc th:first-child,.bj .sc td:first-child{text-align:left;padding-left:4px;font-weight:600;white-space:nowrap;position:sticky;left:0;background:var(--card);z-index:1;max-width:92px;overflow:hidden;text-overflow:ellipsis}
.bj .sc .h{color:var(--muted);font-size:12.5px;font-weight:600}.bj .sc .tot{background:var(--tint);font-weight:700}
.bj .par{display:inline-grid;place-items:center;width:24px;height:24px;border-radius:50%;font-size:12px;font-weight:700;background:var(--p4b)}.bj .par.p3{background:var(--p3b);color:var(--p3)}.bj .par.p5{background:var(--p5b);color:var(--p5)}
.bj .gc{display:inline-grid;place-items:center;width:26px;height:26px;font-weight:600}.bj .gc.birdie{border:1.5px solid var(--accent);border-radius:50%;color:var(--accent)}.bj .gc.eagle{border:3px double var(--gold);border-radius:50%;color:var(--gold)}.bj .gc.bogey{border:1.5px solid var(--muted);border-radius:6px}.bj .gc.dbl{border:3px double var(--p5);border-radius:6px;color:var(--p5)}
.bj .sc .pts{display:block;font-size:10.5px;color:var(--muted);line-height:1}
.bj .legend{display:flex;flex-wrap:wrap;gap:12px;font-size:12.5px;color:var(--muted);margin-top:10px;align-items:center}
.bj .bhero{border-radius:28px;padding:22px;background:radial-gradient(120% 150% at 100% 0%,#1E5A3E 0%,var(--hero) 58%);color:var(--hero-ink)}
.bj .bhero .k{color:var(--gold-l);font-weight:700;font-size:13px}.bj .bhero .w{font-size:clamp(32px,7vw,48px);font-weight:700;letter-spacing:-.035em;line-height:1.02;margin:8px 0}.bj .bhero p{margin:0;color:var(--hero-muted)}
.bj .banner{background:var(--tint);color:var(--ink);border-radius:16px;padding:10px 14px;font-size:13.5px;margin:10px 0}
.bj .acts{display:flex;flex-wrap:wrap;gap:8px;margin-top:12px}.bj .acts .btn{flex:1 1 160px}
.bj .hist .row{gap:10px}
@media (min-width:900px){.bj .btwo{display:grid;grid-template-columns:minmax(0,1.05fr) minmax(0,1fr);gap:14px;align-items:start}.bj .btwo .panel{margin-top:0}}`;
function css() { if (document.getElementById('bj-css')) return; const s = document.createElement('style'); s.id = 'bj-css'; s.textContent = CSS; document.head.append(s); }

// ───────── Vista del juego ─────────
let V = null; // { el, id, mode:'db'|'local'|'demo'|'pub', tab, cur, pend:Map, timer, p (partida) }
const ini = n => esc(String(n || '?').trim().slice(0, 1).toUpperCase());
const resName = (gr, h) => { const d = gr - G.par[h]; return d <= -2 ? ['Eagle', 'r-eagle'] : d === -1 ? ['Birdie', 'r-birdie'] : d === 0 ? ['Par', 'r-par'] : d === 1 ? ['Bogey', 'r-bogey'] : ['+' + d, 'r-dbl']; };
const ro = () => V.mode === 'pub';
const lkey = id => 'bj-local-' + id;
function saveLocal() { if (V.mode !== 'local' && V.mode !== 'demo') return; try { localStorage.setItem(lkey(V.id), JSON.stringify(G)); } catch (e) { } }
function demoGame() {
  return { f: 'mejorbola', juegan: 'Las cañas', par: PAR72.slice(), si: SI72.slice(), terminada: false,
    p: [{ n: 'Juan', h: 12, p: 0 }, { n: 'Carlos', h: 5, p: 1 }, { n: 'Marta', h: 18, p: 0 }, { n: 'Luis', h: 24, p: 1 }],
    sc: [[4, 6, 3, 5, 4, 4, 5, 4, 5, 4], [4, 5, 3, 4, 5, 3, 5, 4, 4, 4], [5, 6, 4, 5, 4, 3, 6, 5, 4, 5], [6, 7, 3, 5, 6, 4, 6, 6, 5, 5]].map(r => r.concat(Array(8).fill(null))) };
}
function fromRow(j, golpes) {
  const p = (j.jugadores || []).map(x => ({ n: String(x.n || 'Jugador').slice(0, 30), h: +x.h || 0, p: x.p ? 1 : 0, u: x.u || null, i: x.i != null ? +x.i : null, b: x.b ? String(x.b).slice(0, 24) : null, s: x.s === 'F' || x.s === 'M' ? x.s : null, e: x.e === 'senior' || x.e === 'junior' ? x.e : null, r: Array.isArray(x.r) ? x.r.filter(h => Number.isInteger(h) && h >= 0 && h < 18).slice(0, 18) : null }));
  const sc = p.map(() => Array(18).fill(null)); (golpes || []).forEach(r => { const [i, h, v] = Array.isArray(r) ? r : [r.jugador, r.hoyo, r.golpes]; if (sc[i] && h >= 1 && h <= 18) sc[i][h - 1] = v; });
  return { f: j.modalidad, juegan: j.juegan || '', par: (j.campo && j.campo.par) || PAR72.slice(), si: (j.campo && j.campo.si) || SI72.slice(), campo: j.campo && j.campo.id ? { id: String(j.campo.id).slice(0, 80), n: String(j.campo.n || '').slice(0, 90), src: j.campo.src || '', h9: j.campo.h9 ? 1 : 0, barras: Array.isArray(j.campo.barras) ? j.campo.barras.slice(0, 12) : null } : null, p, sc, terminada: !!j.terminada, publico: j.publico || null };
}
// ───────── Tarjetas de los campos (OpenStreetMap + validadas por jugadores) ─────────
let TJ = null;
const nrm = s => String(s || '').normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase().replace(/\b(real|club|de|del|la|las|el|los|golf|campo|y)\b/g, ' ').replace(/[^a-z0-9 ]/g, ' ').replace(/\s+/g, ' ').trim();
function tarjetas() {
  if (TJ) return TJ;
  TJ = (async () => {
    let L = [];
    try { const r = await fetch('/data/tarjetas.json', { cache: 'no-cache' }); if (r.ok) L = (await r.json()).campos || []; } catch (e) { }
    if (C && C.url) try {
      const r = await fetch(C.url + '/rest/v1/rpc/social_tarjetas_validadas', { method: 'POST', headers: { apikey: C.key, Authorization: 'Bearer ' + C.key, 'Content-Type': 'application/json' }, body: '{}' });
      if (r.ok) (await r.json()).forEach(v => {
        const o = L.find(x => x.id === v.campo), t = { par: v.par, si: v.si, hoyos: v.par.length, src: v.aprobada ? 'banderin' : 'jugadores', votos: v.votos };
        if (o) Object.assign(o, t); else L.push(Object.assign({ id: v.campo, club: v.club, n: v.club, rec: v.rec }, t));
      });
    } catch (e) { }
    L.forEach(x => { x.k = nrm([x.n, x.club, x.rec, x.prov].join(' ')); });
    return L;
  })();
  return TJ;
}
const tName = x => x.n + (x.rec ? ' · ' + x.rec : '');
function buscaT(L, q, lim = 6) {
  const w = nrm(q).split(' ').filter(Boolean); if (!w.length) return [];
  return L.filter(x => w.every(t => x.k.includes(t))).sort((a, b) => (b.si ? 1 : 0) - (a.si ? 1 : 0) || a.n.localeCompare(b.n)).slice(0, lim);
}
function aplicaT(x) {
  const n = x.par.length;
  if (n === 18) { G.par = x.par.slice(); if (x.si) G.si = x.si.slice(); }
  else { // 9 hoyos: se juegan dos vueltas; hándicap impar en la ida y par en la vuelta (si viene del 1 al 9)
    G.par = x.par.concat(x.par);
    if (x.si) { const nine = x.si.every(v => v <= 9); G.si = nine ? x.si.map(v => v * 2 - 1).concat(x.si.map(v => v * 2)) : x.si.concat(x.si.map(v => v % 2 ? v + 1 : v - 1)); }
  }
  G.campo = { id: x.id, n: tName(x).slice(0, 90), src: x.src || 'osm', h9: n === 9 ? 1 : 0, sinsi: x.si ? 0 : 1,
    barras: Array.isArray(x.barras) && x.barras.length ? x.barras.filter(b => b.sl && b.vc != null).concat(x.barras.filter(b => !(b.sl && b.vc != null))).slice(0, 12).map(b => [String(b.b).slice(0, 24), b.sl || null, b.vc != null ? b.vc : null, b.par || null, b.m || null]) : null };
  G.p.forEach(p => { const B = barrasCampo(); if (B && p.b && !B.some(b => b[0] === p.b)) p.b = null; const c = chDe(p); if (c != null) p.h = c; });
}
async function autoT() { // partida nueva: se carga la tarjeta si el nombre del campo coincide con una sola
  if (!G.nuevo || G.campo || !V.p || !V.p.campo) return;
  const L = await tarjetas(), k = nrm(V.p.campo); if (!k) return;
  let c = L.filter(x => nrm(x.club) === k || nrm(x.n) === k); if (!c.length) c = buscaT(L, V.p.campo, 3);
  const clubs = [...new Set(c.map(x => x.club || x.n))];
  if (clubs.length !== 1) return;
  if (c.length === 1) { aplicaT(c[0]); G.campo.auto = 1; } else G.campo = { opciones: c.map(x => x.id), n: clubs[0] };
  if (V.tab === 'ajustes') paint(true);
}

// Barra fija de «Editar vuelta»: Guardar (y salir) o volver avisando si hay cambios.
function barraEdicion() {
  let b = document.getElementById('bjEd');
  if (!b) { b = document.createElement('div'); b.id = 'bjEd'; b.className = 'bjed glass'; document.body.appendChild(b);
    window.addEventListener('hashchange', () => { if (!/#juego\/.+\/editar/.test(location.hash)) b.remove(); }, { once: true }); }
  const n = V.cambios.size;
  b.innerHTML = `<button type="button" class="btn ghost sm" id="bjEdX">Volver</button><b>Editar vuelta${n ? ' · ' + n + (n === 1 ? ' cambio' : ' cambios') : ''}</b><button type="button" class="btn primary sm" id="bjEdG" ${n ? '' : 'disabled'}>Guardar</button>`;
  b.querySelector('#bjEdX').onclick = () => {
    if (!V.cambios.size) { location.hash = '#partida/' + V.id; return; }
    if (confirm('Tienes cambios sin guardar. ¿Salir sin guardar?')) { V.cambios.clear(); location.hash = '#partida/' + V.id; }
  };
  b.querySelector('#bjEdG').onclick = async () => {
    const g = b.querySelector('#bjEdG'); g.disabled = true;
    try {
      const filas = [...V.cambios.values()];
      if (filas.length) { const r = await C.SB.from('social_golpes').upsert(filas); if (r.error) throw r.error; }
      if (G.terminada && !(await saveJuego({ resultado: resultadoTxt().slice(0, 140) }))) throw new Error('resultado');
      V.cambios.clear(); C.toast('Vuelta guardada'); location.hash = '#partida/' + V.id;
    } catch (e) { g.disabled = false; C.toast('No se ha podido guardar. Revisa la conexión.'); }
  };
}

function firstOpen() { for (let h = 0; h < 18; h++) if (!done(h)) return h; return 17; }

async function vista(el, id, ctx) {
  C = ctx || C; css(); clearInterval(V && V.timer);
  // «#juego/<id>/editar»: corregir una vuelta ya jugada; nada se guarda hasta pulsar «Guardar».
  const edicion = /\/editar$/.test(id); id = id.replace(/\/editar$/, '');
  V = { el, id, mode: id === 'demo' ? 'demo' : 'db', tab: 'juego', cur: 0, pend: new Map(), timer: 0, p: null, edicion, cambios: new Map() };
  el.innerHTML = '<div class="bj">' + (C.backBtn ? C.backBtn() : '') + '<div class="list" aria-busy="true"><div class="skel"></div><div class="skel"></div></div></div>';
  if (V.mode === 'demo') { let s = null; try { s = JSON.parse(localStorage.getItem(lkey('demo'))); } catch (e) { } G = s && s.p ? s : demoGame(); V.cur = firstOpen(); return paint(); }
  try { V.p = await C.partida(id); } catch (e) { el.innerHTML = '<div class="empty"><b>No se ha podido cargar.</b></div>'; return; }
  if (!V.p) { el.innerHTML = '<div class="empty glass panel"><b>Esta partida ya no existe.</b><br><a class="btn primary" href="#partidas">Ver partidas</a></div>'; return; }
  if (!(V.p.mia || (V.p.yo && V.p.yo.estado === 'aceptada'))) { el.innerHTML = '<div class="empty glass panel"><b>El marcador es de los jugadores de la partida.</b>Pide unirte para jugar con ellos.<br><a class="btn primary" href="#partida/' + esc(id) + '">Ver la partida</a></div>'; return; }
  let j = null, golpes = [];
  try {
    const r = await C.SB.from('social_juegos').select('*').eq('partida', id).maybeSingle(); if (r.error) throw r.error; j = r.data;
    if (j) { const r2 = await C.SB.from('social_golpes').select('jugador,hoyo,golpes').eq('partida', id); if (r2.error) throw r2.error; golpes = r2.data || []; }
  } catch (e) { if (C.isMissing(e)) V.mode = 'local'; else { el.innerHTML = '<div class="empty"><b>No se ha podido cargar el marcador.</b>Inténtalo de nuevo en un momento.</div>'; return; } }
  if (V.mode === 'local') { let s = null; try { s = JSON.parse(localStorage.getItem(lkey(id))); } catch (e) { } G = s && s.p ? s : null; }
  else G = j ? fromRow(j, golpes) : null;
  if (!G) { G = { f: '', juegan: 'Las cañas', par: PAR72.slice(), si: SI72.slice(), p: miembros(V.p), sc: [], terminada: false, nuevo: true }; G.sc = G.p.map(() => Array(18).fill(null)); G.f = (F.find(x => x.np.includes(G.p.length)) || F.find(x => x.id === 'stableford')).id; V.tab = 'ajustes'; }
  V.cur = firstOpen(); paint(); autoT();
  if (V.edicion) { barraEdicion(); return; }
  if (V.mode === 'db') V.timer = setInterval(() => { if (!document.hidden) pull(); }, 5000);
}
function miembros(p) {
  const L = [{ n: (p.autorP && p.autorP.nombre) || 'Organiza', h: p.autorP && p.autorP.hcp != null ? Math.round(+p.autorP.hcp) : 18, hi: p.autorP && p.autorP.hcp != null ? +p.autorP.hcp : null, u: p.autor }];
  (p.sol || []).filter(s => s.estado === 'aceptada').forEach(s => L.push({ n: (s.p && s.p.nombre) || 'Jugador', h: s.p && s.p.hcp != null ? Math.round(+s.p.hcp) : 18, hi: s.p && s.p.hcp != null ? +s.p.hcp : null, u: s.jugador }));
  return L.slice(0, 4).map((x, i) => ({ n: String(x.n).split(' ')[0].slice(0, 30), h: x.h, p: i % 2, u: x.u, i: x.hi != null ? x.hi : null, b: null }));
}
async function pull() {
  if (!V || !V.el.querySelector('#bjb') || V.mode !== 'db') { clearInterval(V && V.timer); return; }
  if (G.nuevo) return;
  try {
    const r = await C.SB.from('social_golpes').select('jugador,hoyo,golpes').eq('partida', V.id); if (r.error) return;
    let changed = false;
    (r.data || []).forEach(x => { const k = x.jugador + '-' + (x.hoyo - 1); if (V.pend.has(k) || !G.sc[x.jugador]) return; if (G.sc[x.jugador][x.hoyo - 1] !== x.golpes) { G.sc[x.jugador][x.hoyo - 1] = x.golpes; changed = true; } });
    if (Date.now() - (V.lastJ || 0) > 20000) { V.lastJ = Date.now(); const j = await C.SB.from('social_juegos').select('*').eq('partida', V.id).maybeSingle();
      if (j.data) { const nG = fromRow(j.data, []); nG.sc = G.sc; if (nG.p.length !== G.p.length) nG.sc = nG.p.map((_, i) => G.sc[i] || Array(18).fill(null)); if (JSON.stringify([nG.f, nG.p, nG.par, nG.si, nG.juegan, nG.terminada]) !== JSON.stringify([G.f, G.p, G.par, G.si, G.juegan, G.terminada])) { G = nG; changed = true; } } }
    if (changed && !V.el.querySelector('input:focus')) paint(true);
  } catch (e) { }
}
function setGolpe(i, h, v) {
  const pr = G.p[i], conRaya = pr && pr.r && pr.r.includes(h); // cambiar los golpes quita la raya (hecha en la app)
  if (conRaya) { pr.r = pr.r.filter(x => x !== h); if (!pr.r.length) pr.r = null; }
  G.sc[i][h] = v; saveLocal();
  if (conRaya && V.mode === 'db') saveJuego();
  if (V.mode !== 'db') return;
  const k = i + '-' + h;
  if (V.edicion) { V.cambios.set(k, { partida: V.id, jugador: i, hoyo: h + 1, golpes: v }); barraEdicion(); return; }
  clearTimeout(V.pend.get(k));
  V.pend.set(k, setTimeout(async () => {
    try { const r = await C.SB.from('social_golpes').upsert({ partida: V.id, jugador: i, hoyo: h + 1, golpes: v }); if (r.error) throw r.error;
      if (G.terminada) await saveJuego({ resultado: resultadoTxt().slice(0, 140) }); }
    catch (e) { C.toast('No se ha guardado un golpe. Revisa la conexión.'); }
    V.pend.delete(k);
  }, 450));
}
async function saveJuego(extra = {}) {
  const row = { partida: V.id, modalidad: G.f, juegan: (G.juegan || '').slice(0, 60) || null, jugadores: G.p.map(x => Object.assign({ n: x.n, h: x.h, p: x.p ? 1 : 0, u: x.u || null }, x.i != null && x.i !== '' ? { i: +x.i } : {}, x.b ? { b: x.b } : {}, x.s ? { s: x.s } : {}, x.e ? { e: x.e } : {}, x.r && x.r.length ? { r: x.r } : {})), campo: Object.assign({ par: G.par, si: G.si }, G.campo && G.campo.id ? { id: G.campo.id, n: G.campo.n, src: G.campo.src, h9: G.campo.h9, barras: G.campo.barras || undefined } : {}), terminada: !!G.terminada, ...extra };
  if (JSON.stringify(row.campo).length > 1450 && row.campo.barras) { const c = Object.assign({}, row.campo); c.barras = c.barras.filter(b => b[1]).map(b => b.slice(0, 4)); if (JSON.stringify(c).length > 1450) delete c.barras; row.campo = c; } // límite de Supabase: 1.500
  if (V.mode !== 'db') { delete G.nuevo; saveLocal(); return true; }
  try { const r = await C.SB.from('social_juegos').upsert(row); if (r.error) throw r.error; delete G.nuevo; return true; } catch (e) { C.toast(C.errMsg ? C.errMsg(e) : 'No se ha podido guardar.'); return false; }
}

function paint(soft) {
  const f = fmt(), title = V.mode === 'pub' ? (V.club || 'Partida en directo') : V.mode === 'demo' ? 'Partida de ejemplo' : V.p.campo;
  const tabs = (ro() ? [['juego', 'Marcador'], ['tarjeta', 'Tarjeta']] : [['juego', 'En juego'], ['tarjeta', 'Tarjeta'], ['final', 'Final'], ['ajustes', 'Modalidad']]);
  const back = V.mode === 'demo' ? '<a class="back" href="/social/">‹ Social</a>' : V.mode === 'pub' ? '<a class="back" href="/social/">‹ Banderín Social</a>' : `<a class="back" href="#partida/${esc(V.id)}">‹ La partida</a>`;
  const ban = V.mode === 'demo' ? '<div class="banner">Ejemplo para probar sin cuenta: nada se guarda en Banderín. Crea una partida para jugarla de verdad con tus amigos.</div>'
    : V.mode === 'local' ? '<div class="banner">El directo entre móviles se está activando: por ahora el marcador se guarda solo en este móvil.</div>'
    : V.mode === 'pub' ? '<div class="banner">Lo estás viendo en directo. Se actualiza solo.</div><a class="btn soft block" style="margin:10px 0 0" href="https://apps.apple.com/es/app/id6841592290" target="_blank" rel="noopener">⛳ Hecho con Banderín · Descarga la app y juega tus partidas así</a>' : '';
  const scrollY = window.scrollY;
  V.el.innerHTML = `<div class="bj">${back}
    <div class="bhead"><div><span class="tag">${G.nuevo ? 'Nuevo juego' : esc(f.n)}</span><h1 style="margin-top:6px">${esc(title)}</h1>${G.juegan ? `<div style="color:var(--muted);font-size:14px;margin-top:4px">Se juegan: ${esc(G.juegan)}</div>` : ''}</div></div>
    ${ban}${G.nuevo ? '' : `<div class="bseg glass" role="tablist">${tabs.map(([k, l]) => `<button type="button" role="tab" data-bt="${k}" class="${V.tab === k ? 'on' : ''}" aria-selected="${V.tab === k}">${l}</button>`).join('')}</div>`}
    <div id="bjb"></div></div>`;
  V.el.querySelectorAll('[data-bt]').forEach(b => b.onclick = () => { V.tab = b.dataset.bt; paint(); });
  const box = V.el.querySelector('#bjb');
  if (V.tab === 'ajustes' || G.nuevo) tAjustes(box); else if (V.tab === 'tarjeta') tTarjeta(box); else if (V.tab === 'final') tFinal(box); else tJuego(box);
  if (soft) window.scrollTo(0, scrollY);
}
function board(C2, h) {
  const f = fmt(), mx = Math.max(1, ...C2.rows.map(r => Math.abs(r.v)));
  return `<div class="blive"><i></i>${G.terminada ? 'Terminada' : 'En directo'} · ${esc(f.n)}</div><div class="bstat">${esc(C2.line)}</div><p class="bsub">Hándicap al ${Math.round(f.allow * 100)} % · ${jugados()} de 18 hoyos</p>` +
    C2.rows.map((r, k) => `<div class="brow${k === 0 ? ' lead' : ''}"><span class="pos">${k + 1}</span><div style="min-width:0"><b><span style="display:inline-block;width:10px;height:10px;border-radius:3px;background:${r.c};margin-right:6px"></span>${esc(r.n)}</b><small>${esc(r.s)}</small><div class="bbar"><i style="width:${Math.round(Math.max(0, Math.abs(r.v)) / mx * 100)}%;background:${r.c}"></i></div></div><span class="val">${esc(r.txt)}</span></div>`).join('') +
    (C2.segs ? `<div class="bsegs">${C2.segs.map(s => `<div><b>${esc(s.k)}</b>${s.a ? esc(s.a) + '<br>' : ''}${esc(s.t)}</div>`).join('')}</div>` : '') +
    (h != null && (C2.notes[h] || (h > 0 && C2.notes[h - 1])) ? `<div class="bnote"><b>Hoyo ${C2.notes[h] ? h + 1 : h}:</b> ${esc(C2.notes[h] || C2.notes[h - 1])}</div>` : '');
}
function tJuego(box) {
  const h = V.cur, c = calc();
  if (ro()) { box.innerHTML = `<div class="panel glass">${board(c, firstOpen())}</div>`; return; }
  box.innerHTML = `<div class="btwo"><div class="panel glass">
    <div class="hole"><div class="hnum">${h + 1}</div><div class="hmeta"><b>Par ${G.par[h]}</b><span>Hándicap del hoyo ${G.si[h]}</span></div><button type="button" class="ib" id="bjPrev" aria-label="Hoyo anterior" ${h === 0 ? 'disabled' : ''}>‹</button><button type="button" class="ib" id="bjNext" aria-label="Hoyo siguiente" ${h === 17 ? 'disabled' : ''}>›</button></div>
    <div class="bstrip">${G.par.map((_, k) => `<button type="button" class="${done(k) ? 'd ' : ''}${k === h ? 'c' : ''}" data-h="${k}" aria-label="Hoyo ${k + 1}">${k + 1}</button>`).join('')}</div>
    ${G.p.map((p, i) => { const v = g(i, h), r = rec(strokes(i), h), rn = v == null ? null : resName(v, h);
      return `<div class="pl"><div class="bwho"><span class="bav" style="background:${COL[i]}">${ini(p.n)}</span><div style="min-width:0"><b>${esc(p.n)}</b><small>${fmt().team ? 'Pareja ' + (p.p ? 'B' : 'A') + ' · ' : ''}${r ? '<span class="dots">' + '•'.repeat(r) + '</span> recibe ' + r : 'sin golpes aquí'}${v != null && r ? ' · neto ' + (v - r) : ''}</small></div></div>
        <div><div class="step"><button type="button" data-d="-1" data-i="${i}" aria-label="Un golpe menos para ${esc(p.n)}">−</button><div class="v ${v == null ? 'e' : rn[1]}">${v == null ? G.par[h] : v}</div><button type="button" data-d="1" data-i="${i}" aria-label="Un golpe más para ${esc(p.n)}">+</button></div><div class="res">${rn ? rn[0] : 'toca + o −'}</div></div></div>`; }).join('')}
    <button type="button" class="btn primary block" id="bjGo" style="margin-top:12px">${h === 17 ? 'Ver el final' : 'Siguiente hoyo'}</button>
    <p class="lede" style="margin:10px 2px 0">Los puntos (•) son los golpes que recibe cada uno en este hoyo. Todos los de la partida pueden apuntar y lo veis a la vez.</p></div>
    <div class="panel glass">${board(c, h)}</div></div>`;
  box.querySelectorAll('[data-h]').forEach(b => b.onclick = () => { V.cur = +b.dataset.h; paint(true); });
  box.querySelector('#bjPrev').onclick = () => { if (V.cur > 0) { V.cur--; paint(true); } };
  box.querySelector('#bjNext').onclick = () => { if (V.cur < 17) { V.cur++; paint(true); } };
  box.querySelectorAll('[data-d]').forEach(b => b.onclick = () => { const i = +b.dataset.i, d = +b.dataset.d, cur = g(i, h); const v = cur == null ? G.par[h] + (d > 0 ? 0 : -1) : cur + d; setGolpe(i, h, Math.max(1, Math.min(15, v))); paint(true); });
  box.querySelector('#bjGo').onclick = () => { G.p.forEach((_, i) => { if (g(i, h) == null) setGolpe(i, h, G.par[h]); }); if (h === 17) { V.tab = 'final'; paint(); return; } V.cur++; paint(); window.scrollTo({ top: 0, behavior: 'smooth' }); };
}
function tTarjeta(box) {
  const f = fmt(), sp = f.id === 'stableford' || f.id === 'fbstable', c = calc();
  const cell = (i, h) => { const v = g(i, h); if (v == null) return '<td></td>'; const d = v - G.par[h], k = d <= -2 ? 'eagle' : d === -1 ? 'birdie' : d === 1 ? 'bogey' : d >= 2 ? 'dbl' : ''; const r = rec(strokes(i), h);
    return `<td><span class="gc ${k}">${v}</span>${sp ? `<span class="pts">${pts(i, h)} pts</span>` : r ? `<span class="pts">neto ${v - r}</span>` : ''}</td>`; };
  const half9 = (a, b, lab) => { const hs = [...Array(b - a).keys()].map(k => a + k);
    return `<div class="scroll" style="margin-bottom:12px"><table class="sc"><tr class="h"><th>Hoyo</th>${hs.map(h => `<th>${h + 1}</th>`).join('')}<th class="tot">${lab}</th></tr>
      <tr><td>Par</td>${hs.map(h => `<td><span class="par p${G.par[h]}">${G.par[h]}</span></td>`).join('')}<td class="tot">${hs.reduce((s, h) => s + G.par[h], 0)}</td></tr>
      <tr class="h"><td>Hcp</td>${hs.map(h => `<td>${G.si[h]}</td>`).join('')}<td class="tot"></td></tr>
      ${G.p.map((p, i) => { const pl = hs.filter(h => g(i, h) != null); return `<tr><td><span style="color:${COL[i]}">●</span> ${esc(p.n)}</td>${hs.map(h => cell(i, h)).join('')}<td class="tot">${pl.length ? pl.reduce((s, h) => s + g(i, h), 0) : ''}${sp && pl.length ? `<span class="pts">${pl.reduce((s, h) => s + pts(i, h), 0)} pts</span>` : ''}</td></tr>`; }).join('')}</table></div>`; };
  box.innerHTML = `<div class="panel glass">${half9(0, 9, 'Ida')}${half9(9, 18, 'Vuelta')}<div class="bnote"><b>${esc(c.line)}</b></div>
    <div class="legend"><span><span class="gc birdie">3</span> birdie</span><span><span class="gc eagle">2</span> eagle</span><span><span class="gc bogey">5</span> bogey</span><span><span class="gc dbl">6</span> doble o más</span></div></div>`;
}
function hl() {
  const H = [...Array(18).keys()]; let bir = [], bh = null;
  G.p.forEach((p, i) => { const b = H.filter(h => g(i, h) != null && g(i, h) < G.par[h]); if (b.length) bir.push(p.n + ' ' + b.length); H.forEach(h => { const v = g(i, h); if (v == null) return; const d = v - G.par[h]; if (!bh || d < bh.d) bh = { d, i, h }; }); });
  const tot = G.p.map((p, i) => ({ n: p.n, t: H.reduce((s, h) => s + (g(i, h) || 0), 0) })).sort((a, b) => a.t - b.t);
  return { bir: bir.join(' · ') || 'Ninguno', golpe: bh && bh.d < 0 ? G.p[bh.i].n + ': ' + (bh.d <= -2 ? 'eagle' : 'birdie') + ' en el ' + (bh.h + 1) : '', menos: tot[0].n + ' · ' + tot[0].t };
}
function tFinal(box) {
  const f = fmt(), c = calc(), n = jugados(), w = c.rows[0], tie = c.rows[1] && c.rows[1].v === w.v, last = c.rows[c.rows.length - 1], x = hl();
  box.innerHTML = `<div class="btwo"><div>
    <div class="bhero"><span class="k">${n === 18 || c.fin ? 'Resultado final' : 'Provisional · ' + n + ' de 18 hoyos'}</span><div class="w">${tie ? 'Empate' : esc(w.n) + ' ' + gana(w.n)}</div><p>${esc(f.n)} · ${esc(c.line)}</p></div>
    <div class="panel glass"><h2 style="margin:0 0 6px;font-size:17px">Clasificación</h2>${c.rows.map((r, k) => `<div class="brow${k === 0 ? ' lead' : ''}"><span class="pos">${k + 1}</span><div><b>${esc(r.n)}</b><small>${esc(r.s)}</small></div><span class="val">${esc(r.txt)}</span></div>`).join('')}
      <div class="bnote">Se jugaban <b>${esc((G.juegan || 'el honor').toLowerCase())}</b>${tie ? ': nadie paga, revancha.' : ': ' + (/ y /.test(last.n) ? 'pagan ' : 'paga ') + esc(last.n) + '.'}</div>
      <div class="bnote"><b>Birdies:</b> ${esc(x.bir)}${x.golpe ? '<br><b>Golpe del día:</b> ' + esc(x.golpe) : ''}<br><b>Menos golpes:</b> ${esc(x.menos)}</div></div></div>
    <div class="panel glass"><h2 style="margin:0 0 6px;font-size:17px">Compartir</h2><canvas id="bjCv" width="1080" height="1350" style="width:100%;border-radius:22px;display:block" aria-label="Imagen del resultado"></canvas>
      <div class="acts"><button type="button" class="btn primary" id="bjImg">Compartir imagen</button>${V.mode === 'db' ? '<button type="button" class="btn soft" id="bjLink">Enlace en directo</button>' : ''}</div>
      ${V.mode === 'db' || V.mode === 'local' ? `<div class="acts"><button type="button" class="btn ${G.terminada ? 'ghost' : 'gold'}" id="bjEnd">${G.terminada ? 'Reabrir la partida' : 'Terminar partida'}</button></div>` : ''}
      <p class="lede" style="margin:10px 2px 0">${V.mode === 'demo' ? 'En una partida real queda guardada en «Partidas jugadas» de tu perfil.' : 'Al terminarla queda en «Partidas jugadas» de vuestros perfiles.'}</p></div></div>`;
  dibujar(box.querySelector('#bjCv'), c, x);
  box.querySelector('#bjImg').onclick = () => compartirImagen(box.querySelector('#bjCv'));
  const L = box.querySelector('#bjLink'); if (L) L.onclick = enlace;
  // Al terminar, quien organiza elige: publicarla en el feed (con la tarjeta y los resultados) o dejarla solo para él.
  const terminar = async publicar => {
    G.terminada = !G.terminada;
    if (!(await saveJuego({ resultado: G.terminada ? resultadoTxt().slice(0, 140) : null }))) { G.terminada = !G.terminada; return; }
    if (G.terminada && publicar != null && V.p && V.p.mia) {
      try { await C.SB.from('social_partidas').update({ oculta: !publicar }).eq('id', V.id); } catch (e) { }
      C.toast(publicar ? 'Publicada: ya sale en el feed' : 'Guardada solo para ti, en tu perfil');
      location.hash = publicar ? '#feed' : '#partida/' + V.id;   // sin tener que volver atrás
      return;
    } else C.toast(G.terminada ? 'Guardada en vuestros perfiles' : 'Partida reabierta');
    paint();
  };
  const E = box.querySelector('#bjEnd'); if (E) E.onclick = () => {
    if (G.terminada || !(V.p && V.p.mia) || !C.openSheet) return terminar(null);
    C.openSheet(`<h2 id="sheetT">¿Qué hacemos con la partida?</h2><p class="sub">Si la publicas, tus seguidores verán la tarjeta con los resultados y podrán darle me gusta y comentar.</p>
      <button class="btn primary block" id="bjPub">Publicar en el feed</button><button class="btn soft block" id="bjYo" style="margin-top:8px">Solo para mí, en mi perfil</button>
      <button class="btn ghost block" data-close style="margin-top:8px">Seguir jugando</button>`, s => {
      s.querySelector('#bjPub').onclick = () => { C.closeSheet(); terminar(true); };
      s.querySelector('#bjYo').onclick = () => { C.closeSheet(); terminar(false); };
    });
  };
}
function dibujar(cv, c, x) {
  if (!cv || !cv.getContext) return; const k = cv.getContext('2d'), W = cv.width, H = cv.height, f = fmt();
  const gr = k.createRadialGradient(W * .8, 0, 50, W * .5, H * .3, H); gr.addColorStop(0, '#1F5139'); gr.addColorStop(.55, '#123323'); gr.addColorStop(1, '#06140D'); k.fillStyle = gr; k.fillRect(0, 0, W, H);
  const font = (w, s) => w + ' ' + s + 'px -apple-system,BlinkMacSystemFont,"Instrument Sans","Helvetica Neue",Arial,sans-serif';
  const fit = (t, w, s, max) => { k.font = font(w, s); while (k.measureText(t).width > max && s > 20) { s -= 2; k.font = font(w, s); } return s; };
  const tie = c.rows[1] && c.rows[1].v === c.rows[0].v;
  k.fillStyle = '#E9C77E'; k.font = font(700, 34); k.fillText((f.n + (G.juegan ? ' · ' + G.juegan : '')).slice(0, 48), 80, 130);
  k.fillStyle = '#F4F1E8'; const big = tie ? 'Empate' : c.rows[0].n + ' ' + gana(c.rows[0].n); fit(big, 700, 96, W - 160); k.fillText(big, 80, 250);
  k.fillStyle = '#BFCDC4'; fit(c.line, 500, 36, W - 160); k.fillText(c.line, 80, 310);
  let y = 390; c.rows.forEach((r, i) => { k.fillStyle = 'rgba(255,255,255,.08)'; k.beginPath(); k.roundRect ? k.roundRect(80, y, W - 160, 96, 24) : k.rect(80, y, W - 160, 96); k.fill();
    k.fillStyle = r.c; k.beginPath(); k.arc(130, y + 48, 14, 0, 7); k.fill(); k.fillStyle = '#F4F1E8'; fit(r.n, 600, 40, W - 520); k.fillText(r.n, 160, y + 62);
    k.font = font(700, 42); const t = r.txt; k.fillText(t, W - 110 - k.measureText(t).width, y + 63); y += 114; });
  y += 20; k.fillStyle = 'rgba(255,255,255,.16)'; k.fillRect(80, y, W - 160, 2); y += 60;
  [['Birdies', x.bir], ['Golpe del día', x.golpe], ['Menos golpes', x.menos]].filter(a => a[1]).forEach(([a, b]) => { k.fillStyle = '#E9C77E'; k.font = font(700, 28); k.fillText(a, 80, y); k.fillStyle = '#F4F1E8'; fit(b, 600, 38, W - 160); k.fillText(b, 80, y + 48); y += 110; });
  k.fillStyle = '#BFCDC4'; k.font = font(500, 30); k.fillText(((V.p && V.p.campo) || V.club || 'Partida de ejemplo').slice(0, 40) + ' · ' + jugados() + ' hoyos', 80, H - 80);
  k.fillStyle = '#F4F1E8'; k.font = font(700, 38); const brand = 'banderín.es'; k.fillText(brand, W - 80 - k.measureText(brand).width, H - 78);
}
async function compartirImagen(cv) {
  const blob = await new Promise(r => cv.toBlob(r, 'image/png')); if (!blob) return;
  const file = new File([blob], 'banderin-partida.png', { type: 'image/png' });
  try { if (navigator.canShare && navigator.canShare({ files: [file] })) { await navigator.share({ files: [file], title: 'Banderín · ' + fmt().n }); return; } } catch (e) { if (e && e.name === 'AbortError') return; }
  const a = document.createElement('a'); a.href = URL.createObjectURL(blob); a.download = 'banderin-partida.png'; document.body.append(a); a.click(); a.remove(); setTimeout(() => URL.revokeObjectURL(a.href), 4000);
}
async function enlace() {
  if (!G.publico) { const t = (crypto.randomUUID && crypto.randomUUID()) || null; if (!t) return; G.publico = t; if (!(await saveJuego({ publico: t }))) { G.publico = null; return; } }
  const url = location.origin + '/social/#directo/' + G.publico;
  if (C.share) C.share('Sigue nuestra partida en directo · ' + fmt().n, url); else try { await navigator.clipboard.writeText(url); C.toast('Enlace copiado'); } catch (e) { }
}
function tAjustes(box) {
  const n = N(), groups = [...new Set(F.map(x => x.g))];
  box.innerHTML = `<div class="panel glass"><h2 style="margin:0 0 4px;font-size:17px">El campo</h2>${campoHTML()}
      <p class="lede" style="margin:12px 0 6px"><b>Ajustar hoyo a hoyo.</b> Toca un hoyo para cambiar su par (3, 4 o 5).</p>
      <div class="pars">${G.par.map((v, h) => `<button type="button" class="p${v}" data-par="${h}" aria-label="Hoyo ${h + 1}: par ${v}">${v}</button>`).join('')}</div><p class="lede" style="margin:0">Par ${G.par.reduce((a, b) => a + b, 0)}</p>
      <details style="margin-top:8px"><summary style="cursor:pointer;font-weight:600;font-size:14px;padding:6px 0">Hándicap de cada hoyo (para repartir los golpes)</summary><div class="sis">${G.si.map((v, h) => `<input id="bjsi${h}" type="number" inputmode="numeric" min="1" max="18" value="${v}" aria-label="Hándicap del hoyo ${h + 1}">`).join('')}</div><p class="lede" style="margin:6px 0 0" id="bjsiMsg">Del 1 (el más difícil) al 18, sin repetir.</p></details>${V.mode === 'db' || V.mode === 'local' ? '<button type="button" class="btn soft block" id="bjProp" style="margin-top:10px">Proponer esta tarjeta para el campo</button>' : ''}</div>
    <div class="panel glass"><h2 style="margin:0 0 4px;font-size:17px">Jugadores</h2><p class="lede" style="margin:0 0 6px">Elige las barras de cada uno y su hándicap (índice): calculamos el hándicap de campo con el slope de esas barras. Si el campo no tiene esos datos, escribe el hándicap de campo a mano. Puedes añadir a alguien sin cuenta.</p>
    ${G.p.map((p, i) => `<div class="prow"><span class="bav" style="background:${COL[i]}">${ini(p.n)}</span><input class="in" id="bjn${i}" maxlength="30" value="${esc(p.n)}" aria-label="Nombre del jugador ${i + 1}"><input class="in" id="bjh${i}" type="number" inputmode="numeric" min="-5" max="54" value="${esc(p.h)}" aria-label="Hándicap de juego de ${esc(p.n)}"><button type="button" class="ib" data-rm="${i}" aria-label="Quitar a ${esc(p.n)}" ${n <= 1 ? 'disabled' : ''}>×</button>${barraRow(p, i)}${fmt().team ? `<button type="button" class="team" data-tm="${i}" style="background:${p.p ? '#B8862B' : '#1F6B45'}">Pareja ${p.p ? 'B' : 'A'}</button>` : ''}</div>`).join('')}
    ${n < 4 ? '<button type="button" class="btn soft block" id="bjAdd" style="margin-top:8px">Añadir jugador</button>' : ''}</div>
    <div class="panel glass"><h2 style="margin:0 0 4px;font-size:17px">Modalidad</h2><p class="lede" style="margin:0">Cada una aplica el porcentaje de hándicap que recomiendan las Reglas de Hándicap.</p>
    ${groups.map(gn => `<p class="grp">${esc(gn)}</p><div class="fmts">${F.filter(x => x.g === gn).map(x => { const ok = x.np.includes(n); return `<button type="button" class="fmt${x.id === G.f ? ' on' : ''}" data-f="${x.id}" ${ok ? '' : 'disabled'}><b>${x.n}</b><span>${x.d}</span><em>${ok ? 'Hándicap ' + Math.round(x.allow * 100) + ' %' : 'Necesita ' + x.np.join(' o ') + (x.np.join() === '1' ? ' jugador' : ' jugadores')}</em></button>`; }).join('')}</div>`).join('')}</div>
    <div class="panel glass"><h2 style="margin:0 0 8px;font-size:17px">Qué os jugáis</h2><div class="chips">${STK.map(s => `<button type="button" class="${G.juegan === s ? 'on' : ''}">${s}</button>`).join('')}</div>
      <input class="in" id="bjStake" maxlength="60" value="${esc(G.juegan || '')}" placeholder="Las cañas, la comida, 1 € por punto…">
      <p class="lede" style="margin:8px 2px 0">Banderín solo dice quién gana y quién paga: lo que os juguéis lo arregláis entre vosotros.</p>
      <button type="button" class="btn primary block" id="bjSave" style="margin-top:12px">${G.nuevo ? 'Empezar a jugar' : 'Guardar cambios'}</button></div>`;
  G.p.forEach((p, i) => { box.querySelector('#bjn' + i).oninput = e => { p.n = e.target.value.trim().slice(0, 30) || 'Jugador'; }; box.querySelector('#bjh' + i).onchange = e => { p.h = Math.max(-5, Math.min(54, parseInt(e.target.value) || 0)); };
    const bs = box.querySelector('#bjb' + i); if (bs) bs.onchange = e => { p.b = e.target.value || null; const c = chDe(p); if (c != null) p.h = c; paint(true); };
    const bi = box.querySelector('#bji' + i); if (bi) bi.onchange = e => { const v = parseFloat(String(e.target.value).replace(',', '.')); p.i = isNaN(v) ? null : Math.max(-10, Math.min(54, Math.round(v * 10) / 10)); const c = chDe(p); if (c != null) p.h = c; paint(true); }; });
  box.querySelectorAll('[data-rm]').forEach(b => b.onclick = () => { const i = +b.dataset.rm; G.p.splice(i, 1); G.sc.splice(i, 1); fixF(); paint(); });
  box.querySelectorAll('[data-tm]').forEach(b => b.onclick = () => { const i = +b.dataset.tm; G.p[i].p = G.p[i].p ? 0 : 1; paint(true); });
  const add = box.querySelector('#bjAdd'); if (add) add.onclick = () => { G.p.push({ n: 'Invitado', h: 18, p: G.p.length % 2, u: null }); G.sc.push(Array(18).fill(null)); fixF(); paint(true); };
  box.querySelectorAll('[data-f]').forEach(b => b.onclick = () => { G.f = b.dataset.f; fixF(); paint(true); });
  box.querySelectorAll('[data-par]').forEach(b => b.onclick = () => { const h = +b.dataset.par; G.par[h] = G.par[h] === 5 ? 3 : G.par[h] + 1; if (G.campo) G.campo.src = 'ajustada'; paint(true); });
  tarjetaUI(box);
  box.querySelectorAll('.chips button').forEach(b => b.onclick = () => { G.juegan = b.textContent; paint(true); });
  box.querySelector('#bjStake').oninput = e => { G.juegan = e.target.value; };
  box.querySelector('#bjSave').onclick = async () => {
    const si = G.si.map((_, h) => parseInt(box.querySelector('#bjsi' + h).value) || 0);
    if ([...new Set(si)].length === 18 && si.every(v => v >= 1 && v <= 18)) G.si = si; else { box.querySelector('#bjsiMsg').textContent = 'Revisa el hándicap de los hoyos: del 1 al 18 sin repetir. Se mantiene el anterior.'; }
    fixF(); if (fmt().team) { const [A, B] = teams(); if (A.length !== 2 || B.length !== 2) { C.toast('Haced dos parejas de dos.'); return; } }
    const nuevo = !!G.nuevo; if (await saveJuego()) { V.tab = 'juego'; V.cur = firstOpen(); paint(); C.toast(nuevo ? '¡A jugar! ' + fmt().n : 'Guardado'); if (nuevo && V.mode === 'db') V.timer = setInterval(() => { if (!document.hidden) pull(); }, 5000); }
  };
}
function barraRow(p, i) {
  const B = barrasCampo(), esM = n => /mujer/i.test(n), suyas = B && p.s ? B.filter(b => esM(b[0]) === (p.s === 'F')) : B, opts = (suyas && suyas.length ? suyas.map(b => b[0]) : B ? B.map(b => b[0]) : BARRAS.map(b => b[0]));
  const c = chDe(p), x = B && p.b ? B.find(b => b[0] === p.b) : null;
  const note = c != null ? `Hándicap de campo ${c}: índice ${String(p.i).replace('.', ',')} · slope ${x[1]} · VC ${String(x[2]).replace('.', ',')}` : p.b && B ? 'Escribe su índice para calcularlo' : !B ? 'Sin slope de este campo: hándicap de campo a mano' : '';
  return `<div class="pbar"><span class="bdot" style="background:${bCol(p.b)}"></span><select class="in" id="bjb${i}" aria-label="Barras de ${esc(p.n)}"><option value="">Barras…</option>${opts.map(o => `<option${o === p.b ? ' selected' : ''}>${esc(o)}</option>`).join('')}</select><input class="in" id="bji${i}" inputmode="decimal" placeholder="Índice" value="${p.i != null ? esc(String(p.i).replace('.', ',')) : ''}" aria-label="Índice de hándicap de ${esc(p.n)}"><small>${esc(note)}</small></div>`;
}
function campoHTML() {
  const c = G.campo, srcTxt = { cdg: 'Tarjeta de CamposDeGolf.es', club: 'Tarjeta de fuentes públicas, revisada por Banderín', osm: 'Tarjeta de OpenStreetMap', jugadores: 'Tarjeta comprobada por jugadores de Banderín', banderin: 'Tarjeta revisada por Banderín', ajustada: 'Tarjeta ajustada a mano' };
  let h = '';
  if (c && c.id) h = `<div class="tjcur"><b>${esc(c.n)}</b><span>${esc(srcTxt[c.src] || 'Tarjeta del campo')}${c.h9 ? ' · 9 hoyos, se juegan dos vueltas' : ''} · par ${G.par.reduce((a, b) => a + b, 0)}</span>${c.barras ? '<div class="bchips">' + c.barras.map(b => `<span><i style="background:${bCol(b[0])}"></i>${esc(b[0])}${b[4] ? ' · ' + Number(b[4]).toLocaleString('es-ES') + ' m' : ''}${b[1] ? ' · slope ' + b[1] : ''}${b[2] != null ? ' · VC ' + String(b[2]).replace('.', ',') : ''}</span>`).join('') + '</div>' : ''}${c.sinsi ? '<em>Falta el hándicap de cada hoyo: cópialo de la tarjeta del club, abajo.</em>' : ''}${c.auto ? '<em class="ok">La hemos cargado por el nombre del campo de la partida. Compruébala.</em>' : ''}</div>`;
  else if (c && c.opciones) h = `<p class="lede" style="margin:0 0 6px">${esc(c.n)} tiene varios recorridos. ¿Cuál jugáis?</p><div class="tjres" id="bjTop"></div>`;
  else h = '<p class="lede" style="margin:0 0 6px">Busca el campo para cargar su tarjeta: par y hándicap de cada hoyo. Así salen bien los birdies, los bogeys y los golpes que recibe cada uno.</p>';
  return h + `<input class="in" id="bjTq" type="search" autocomplete="off" placeholder="${c && c.id ? 'Cambiar de campo…' : 'Busca tu campo: nombre, pueblo o provincia'}" aria-label="Buscar campo"><div class="tjres" id="bjTr"></div>
    <p class="tjsrc">Tarjetas: CamposDeGolf.es, © colaboradores de OpenStreetMap y jugadores de Banderín. Si no está tu campo o algo no cuadra, ajústala abajo y proponla.</p>`;
}
function tarjetaUI(box) {
  const q = box.querySelector('#bjTq'), res = box.querySelector('#bjTr'); if (!q) return;
  const item = x => `<button type="button" data-tj="${esc(x.id)}"><b>${esc(tName(x))}</b><span>${esc([x.prov, (x.hoyos || x.par.length) + ' hoyos', 'par ' + x.par.reduce((a, b) => a + b, 0), x.si ? '' : 'sin hándicap por hoyo'].filter(Boolean).join(' · '))}</span></button>`;
  const pick = async id => { const L = await tarjetas(), x = L.find(t => t.id === id); if (!x) return; aplicaT(x); paint(true); C.toast('Tarjeta cargada: ' + tName(x)); };
  const wire = el => el.querySelectorAll('[data-tj]').forEach(b => b.onclick = () => pick(b.dataset.tj));
  if (G.campo && G.campo.opciones) tarjetas().then(L => { const t = box.querySelector('#bjTop'); if (!t) return; t.innerHTML = G.campo.opciones.map(id => L.find(x => x.id === id)).filter(Boolean).map(item).join(''); wire(t); });
  q.oninput = async () => {
    const L = await tarjetas(), r = buscaT(L, q.value);
    res.innerHTML = q.value.trim().length < 2 ? '' : r.length ? r.map(item).join('') : '<p class="lede" style="margin:6px 2px">Aún no tenemos la tarjeta de ese campo. Copia el par y el hándicap de cada hoyo abajo y proponla: en cuanto otro jugador la confirme, la tendrá todo el mundo.</p>';
    wire(res);
  };
  const pr = box.querySelector('#bjProp'); if (pr) pr.onclick = async () => {
    const si = G.si.map((_, h) => parseInt(box.querySelector('#bjsi' + h).value) || 0);
    if (!([...new Set(si)].length === 18 && si.every(v => v >= 1 && v <= 18))) { C.toast('Revisa el hándicap de los hoyos: del 1 al 18 sin repetir.'); return; }
    if (!C.ME) { C.toast('Entra en tu cuenta para proponer la tarjeta.'); return; }
    const c = G.campo || {}, club = (c.n || (V.p && V.p.campo) || '').slice(0, 120); if (club.length < 2) { C.toast('Busca primero el campo o ponlo en la partida.'); return; }
    const h9 = c.h9, row = { campo: (c.id || ('club:' + nrm(club))).slice(0, 80), club, rec: null, par: h9 ? G.par.slice(0, 9) : G.par, si: h9 ? si.slice(0, 9).map(v => Math.ceil(v / 2)) : si };
    if (h9 && [...new Set(row.si)].length !== 9) { row.par = G.par; row.si = si; }
    pr.disabled = true;
    try { const r = await C.SB.from('social_tarjetas').upsert(row, { onConflict: 'campo,autor' }); if (r.error) throw r.error; G.si = si; C.toast('Gracias. Cuando otro jugador confirme la misma tarjeta, la verá todo el mundo.'); }
    catch (e) { C.toast(C.isMissing && C.isMissing(e) ? 'Aún no se pueden proponer tarjetas: falta activarlo en Banderín.' : (e.message && /Demasiadas/.test(e.message) ? 'Has propuesto muchas tarjetas hoy. Prueba mañana.' : 'No se ha podido enviar. Inténtalo de nuevo.')); }
    pr.disabled = false;
  };
}
function fixF() { if (!fmt().np.includes(N())) G.f = (F.find(x => x.np.includes(N())) || F.find(x => x.id === 'stableford')).id; if (fmt().team) { const [A, B] = teams(); if (A.length !== 2 || B.length !== 2) G.p.forEach((p, i) => p.p = i % 2); } }

// ───────── Enlace público en directo ─────────
async function publico(el, token, ctx) {
  C = ctx || C; css(); clearInterval(V && V.timer);
  V = { el, id: token, mode: 'pub', tab: 'juego', cur: 0, pend: new Map(), timer: 0, p: null };
  const load = async () => {
    if (!C.url) return null;
    try { const r = await fetch(C.url + '/rest/v1/rpc/social_juego_publico', { method: 'POST', headers: { apikey: C.key, Authorization: 'Bearer ' + C.key, 'Content-Type': 'application/json' }, body: JSON.stringify({ t: token }) }); if (!r.ok) return null; return await r.json(); } catch (e) { return null; }
  };
  const d = await load();
  if (!d || !d.modalidad) { el.innerHTML = '<div class="empty glass panel" style="margin-top:18px"><b>Este directo no existe o ya no se comparte.</b><br><a class="btn primary" href="/social/">Ver Banderín Social</a></div>'; return; }
  V.club = d.club; G = fromRow(d, d.golpes); paint();
  V.timer = setInterval(async () => { if (!el.querySelector('#bjb')) { clearInterval(V.timer); return; } if (document.hidden) return; const x = await load(); if (x && x.modalidad) { G = fromRow(x, x.golpes); paint(true); } }, 10000);
}

// ───────── En la ficha de la partida y en el perfil ─────────
async function seccion(el, p, ctx) {
  C = ctx || C; css(); if (!el) return;
  let j = null; try { const r = await C.SB.from('social_juegos').select('modalidad,terminada,resultado').eq('partida', p.id).maybeSingle(); if (!r.error) j = r.data; } catch (e) { }
  const f = j && F.find(x => x.id === j.modalidad);
  el.innerHTML = `<div class="sec"><h2>Juego en directo</h2></div><div class="panel glass bj"><div class="row" style="border:0;padding:0">
    <span class="bav" style="background:var(--hero);color:var(--gold-l)">⛳</span><div class="grow" style="min-width:0"><b>${j ? esc(f ? f.n : 'Partida') + (j.terminada ? ' · terminada' : ' · en juego') : 'Jugad la partida con marcador'}</b>
    <span style="display:block;color:var(--muted);font-size:13.5px">${j ? esc(j.resultado || 'Apuntad los golpes hoyo a hoyo y el marcador se calcula solo.') : 'Elegid modalidad (match play, sindicato, skins, mejor bola…), apuntad los golpes y Banderín cuenta los puntos con el hándicap.'}</span></div></div>
    <a class="btn ${j ? 'soft' : 'primary'} block" href="#juego/${esc(p.id)}" style="margin-top:12px">${j ? (j.terminada ? 'Ver el resultado' : 'Abrir el marcador') : 'Jugar en directo'}</a></div>`;
}
async function lista(el, ctx) {
  C = ctx || C; css(); if (!el) return;
  try {
    const r = await C.SB.from('social_juegos').select('partida,modalidad,resultado,terminada,actualizado,social_partidas(campo,fecha)').eq('terminada', true).order('actualizado', { ascending: false }).limit(20);
    if (r.error) throw r.error; const L = r.data || []; if (!L.length) { el.innerHTML = ''; return; }
    el.innerHTML = `<div class="sec"><h2>Partidas jugadas</h2></div><div class="panel glass bj hist">${L.map(x => { const f = F.find(y => y.id === x.modalidad), pp = x.social_partidas || {};
      return `<a class="row" href="#juego/${esc(x.partida)}" style="text-decoration:none;color:inherit"><div class="grow" style="min-width:0"><b>${esc(pp.campo || 'Partida')}</b><span style="display:block;color:var(--muted);font-size:13px">${esc(pp.fecha || '')} · ${esc(f ? f.n : '')}</span><span style="display:block;font-size:13.5px">${esc((x.resultado || '').replace(/^[^·]+· /, ''))}</span></div><span aria-hidden="true">›</span></a>`; }).join('')}</div>`;
  } catch (e) { el.innerHTML = ''; }
}
window.BJ = { vista, publico, seccion, lista, F };
})();
