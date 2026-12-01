// Banderín Social (versión de prueba) · partidas, busco pareja, amigos y perfiles de jugador.
// Usa las cuentas de Banderín (Supabase). Sin sesión, o si la base de datos aún no está preparada,
// enseña una vista previa con datos de ejemplo y no guarda nada.
(() => {
'use strict';
const $ = s => document.querySelector(s), view = $('#view');
const esc = s => String(s ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const CU = window.CUENTA || {};
const SB = window.supabase && CU.url ? window.supabase.createClient(CU.url, CU.key, {
  auth: { flowType: 'pkce', persistSession: true, autoRefreshToken: true, detectSessionInUrl: true } }) : null;

// ───────── Fechas ─────────
const pad = n => String(n).padStart(2, '0');
const isoOf = d => d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate());
const TODAY = isoOf(new Date());
const addDays = (n, base = new Date()) => { const d = new Date(base); d.setDate(d.getDate() + n); return isoOf(d); };
const D = s => new Date(s + 'T12:00:00');
const F = {};
const fmt = (k, o) => F[k] || (F[k] = new Intl.DateTimeFormat('es-ES', o));
const dow = s => fmt('w', { weekday: 'short' }).format(D(s)).replace('.', '');
const mon = s => fmt('m', { month: 'short' }).format(D(s)).replace('.', '');
const dlong = s => fmt('l', { weekday: 'long', day: 'numeric', month: 'long' }).format(D(s));
const when = s => s === TODAY ? 'Hoy' : s === addDays(1) ? 'Mañana' : dlong(s).replace(/^./, c => c.toUpperCase());
const hhmm = h => h ? h.slice(0, 5) : '';
const weekend = () => { const d = new Date(), w = d.getDay(); const toSat = (6 - w + 7) % 7; const sat = w === 0 ? addDays(-1) : addDays(toSat); return [w === 0 ? TODAY : sat, addDays(w === 0 ? 0 : toSat + 1)]; };

// ───────── Datos de Banderín: clubes, provincias y torneos por parejas ─────────
const TT = Array.isArray(window.TORNEOS) ? window.TORNEOS : [];
const CLUBS = new Map(), CINFO = new Map();   // club -> provincia · club -> [localidad, provincia, lat, lng, hoyos]
(window.CLUBES || []).forEach(c => { CLUBS.set(c[0], c[2]); CINFO.set(c[0], c.slice(1)); });
TT.forEach(t => { if (t.club && t.prov && t.prov !== 'Por confirmar' && !CLUBS.has(t.club)) { CLUBS.set(t.club, t.prov); CINFO.set(t.club, [(t.city || '').split(' (')[0], t.prov, t.ll ? t.ll[0] : null, t.ll ? t.ll[1] : null, 0]); } });
const fold = x => String(x || '').normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase();
const CLIST = [...CLUBS.keys()].map(k => [k, fold(k + ' ' + ((CINFO.get(k) || [])[0] || ''))]);
const findClubs = (txt, skip = []) => { const w = fold(txt).split(/\s+/).filter(Boolean); return w.length ? CLIST.filter(([k, f]) => !skip.includes(k) && w.every(x => f.includes(x))).slice(0, 7).map(([k]) => k) : []; };
const whereOf = c => { const i = CINFO.get(c); return i ? [i[0], i[1]].filter(Boolean).join(', ') : ''; };
const mapsUrl = c => 'https://www.google.com/maps/search/?api=1&query=' + encodeURIComponent(c + (whereOf(c) ? ', ' + whereOf(c) : ''));
const clubSugg = L => L.map(k => `<button type="button" data-c="${esc(k)}">${esc(k)}<small>${esc(whereOf(k))}</small></button>`).join('');
const PROVS = [...new Set([...CLUBS.values()])].sort((a, b) => a.localeCompare(b, 'es'));
// Perfil único: la parte privada (para «Encajan conmigo» en Torneos) usa los clubes tal como los publican los torneos.
const TCLIST = [...new Set(TT.map(t => t.club).filter(Boolean))].map(k => [k, fold(k + ' ' + ((CINFO.get(k) || [])[0] || ''))]);
const findTClubs = (txt, skip = []) => { const w = fold(txt).split(/\s+/).filter(Boolean); return w.length ? TCLIST.filter(([k, f]) => !skip.includes(k) && w.every(x => f.includes(x))).slice(0, 7).map(([k]) => k) : []; };
const CCAA = ['Andalucía', 'Aragón', 'Canarias', 'Cantabria', 'Castilla y León', 'Castilla-La Mancha', 'Cataluña', 'Comunidad de Madrid', 'Comunidad Foral de Navarra', 'Comunitat Valenciana', 'Extremadura', 'Galicia', 'Illes Balears', 'La Rioja', 'País Vasco', 'Principado de Asturias', 'Región de Murcia', 'Ceuta', 'Melilla'];
const tid = t => { let h = 2166136261; const u = t.url || ''; for (let i = 0; i < u.length; i++) { h ^= u.charCodeAt(i); h = Math.imul(h, 16777619) >>> 0 } return h.toString(36) };
const PAREJAS = TT.filter(t => t.form === 'Parejas' && t.s >= TODAY && t.s <= addDays(60) && t.cat !== 'Juvenil' && t.cat !== 'Profesional')
  .sort((a, b) => a.s.localeCompare(b.s));
const safeUrl = u => /^https:\/\//.test(u || '') ? u : '';

// ───────── Estado ─────────
let ME = null, EST = null, MYP = null, MYC = null, DEMO = true, NOSQL = false;
// Red (seguir, privado, me gusta, comentarios, feed): RED = false si la migración del 1/12 aún no está.
let RED = false, MYX = null, PRIV = false;
let CHAT = 0;
let FIL = { prov: '', cuando: 'todas', hcp: false, tipo: '' };

// ───────── Utilidades de interfaz ─────────
const PAL = ['#17643F', '#1E5A3E', '#8A6D3B', '#2F6F5E', '#46664F', '#6B5A2E', '#24543F', '#5B7351'];
const colorOf = id => { let h = 0; for (const c of String(id)) h = (h * 31 + c.charCodeAt(0)) >>> 0; return PAL[h % PAL.length]; };
const ini = n => String(n || '?').trim().split(/\s+/).slice(0, 2).map(w => w[0]).join('').toUpperCase();
const av = (p, size = 's') => { const u = p && (p._fotoLocal || (p.foto && FOTO.get(p.foto)));
  return `<span class="av ${size}" style="background:${colorOf(p && p.user_id)}" aria-hidden="true">${u ? `<img src="${esc(u)}" alt="" loading="lazy" decoding="async">` : esc(ini(p && p.nombre))}</span>`; };

// Foto: se recorta a un cuadrado de 512 px y se vuelve a codificar en el navegador (fuera EXIF y ubicación).
async function prepararFoto(file) {
  if (!file || !/^image\//.test(file.type || 'image/')) throw new Error('foto: no es una imagen');
  if (file.size > 25e6) throw new Error('foto: demasiado grande');
  let bmp;
  try { bmp = await createImageBitmap(file, { imageOrientation: 'from-image' }); }
  catch (e) { bmp = await new Promise((ok, ko) => { const i = new Image(); i.onload = () => ok(i); i.onerror = () => ko(new Error('foto: formato')); i.src = URL.createObjectURL(file); }); }
  const w = bmp.width, h = bmp.height, s = Math.min(w, h), N = Math.min(512, s);
  const cv = document.createElement('canvas'); cv.width = cv.height = N;
  cv.getContext('2d').drawImage(bmp, (w - s) / 2, (h - s) / 2, s, s, 0, 0, N, N);
  const toB = (t, qy) => new Promise(ok => cv.toBlob(ok, t, qy));
  let b = await toB('image/webp', .86);
  if (!b || b.type !== 'image/webp') b = await toB('image/jpeg', .86);
  if (!b || b.size > 400000) b = await toB('image/jpeg', .7);
  if (!b) throw new Error('foto: formato');
  return b;
}
async function borrarFotos(keep) {
  try { const { data } = await SB.storage.from('avatares').list(ME.id, { limit: 50 }); const rm = (data || []).map(o => ME.id + '/' + o.name).filter(n => n !== keep); if (rm.length) await SB.storage.from('avatares').remove(rm); } catch (e) { }
}
const hcpTxt = h => h == null || h === '' ? '—' : String(Number(h).toFixed(1)).replace('.', ',');
const hcpRange = p => p.hcp_min == null && p.hcp_max == null ? 'Cualquiera' : p.hcp_min != null && p.hcp_max != null ? hcpTxt(p.hcp_min) + ' – ' + hcpTxt(p.hcp_max) : p.hcp_min != null ? 'Desde ' + hcpTxt(p.hcp_min) : 'Hasta ' + hcpTxt(p.hcp_max);
const seats = (n, on) => `<span class="seats" aria-label="${on} de ${n} plazas ocupadas">${Array.from({ length: n }, (_, i) => `<i class="${i < on ? 'on' : ''}"></i>`).join('')}<em>${on >= n ? 'Completa' : (n - on) + (n - on === 1 ? ' libre' : ' libres')}</em></span>`;
const dateBox = (f, h) => `<div class="date"><small>${esc(dow(f))}</small><b>${D(f).getDate()}</b><span>${esc(mon(f))}${h ? ' · ' + esc(hhmm(h)) : ''}</span></div>`;
const I = {
  share: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3v12M7 8l5-5 5 5"/><path d="M5 13v6a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2v-6"/></svg>',
  wa: '<svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 2a10 10 0 0 0-8.6 15.1L2 22l5-1.3A10 10 0 1 0 12 2zm0 18.2a8.2 8.2 0 0 1-4.2-1.2l-.3-.2-3 .8.8-2.9-.2-.3A8.2 8.2 0 1 1 12 20.2zm4.5-6.1c-.2-.1-1.5-.7-1.7-.8s-.4-.1-.6.1-.6.8-.8 1-.3.2-.5.1a6.7 6.7 0 0 1-3.3-2.9c-.3-.4.2-.4.7-1.3.1-.2 0-.3 0-.4l-.8-1.8c-.2-.5-.4-.4-.6-.4h-.5a1 1 0 0 0-.7.3 3 3 0 0 0-.9 2.2 5.2 5.2 0 0 0 1.1 2.7 11.8 11.8 0 0 0 4.5 4c1.7.7 2.3.8 3.2.6a2.7 2.7 0 0 0 1.8-1.2 2.2 2.2 0 0 0 .2-1.3c-.1-.1-.3-.2-.5-.3z"/></svg>',
  mail: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="5" width="18" height="14" rx="2"/><path d="M3 7l9 6 9-6"/></svg>',
  lock: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/></svg>',
  back: '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M15 18l-6-6 6-6"/></svg>',
  plus: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><path d="M12 5v14M5 12h14"/></svg>',
  heart: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"><path d="M12 20s-7-4.4-7-10a4 4 0 0 1 7-2.6A4 4 0 0 1 19 10c0 5.6-7 10-7 10z"/></svg>',
  bubble: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"><path d="M4 5h16v11H9l-5 4z"/></svg>',
  check: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12.5l4.5 4.5L19 7.5"/></svg>',
};
let tT = 0;
function toast(m) { const t = $('#toast'); t.textContent = m; t.classList.add('on'); clearTimeout(tT); tT = setTimeout(() => t.classList.remove('on'), 2800); }
function openSheet(html, after) {
  $('#sheetBody').innerHTML = html; const s = $('#sheet'); s.classList.add('on'); document.body.style.overflow = 'hidden';
  const f = s.querySelector('input,textarea,select,button'); if (f) setTimeout(() => f.focus(), 60);
  if (after) after(s);
}
function closeSheet() { $('#sheet').classList.remove('on'); document.body.style.overflow = ''; }
$('#sheet').addEventListener('click', e => { if (e.target.id === 'sheet' || e.target.closest('[data-close]')) closeSheet(); });
addEventListener('keydown', e => { if (e.key === 'Escape') closeSheet(); });
function errMsg(e) {
  const m = String((e && (e.message || e.error_description)) || e || '');
  if (/usuario: ocupado/.test(m)) return 'Ese nombre de usuario ya lo tiene otra persona. Prueba con otro.';
  if (/usuario: formato/.test(m)) return 'El usuario solo puede llevar minúsculas, números, punto y guion bajo (de 3 a 20).';
  if (/limite/.test(m)) return 'Has llegado al límite de hoy. Prueba mañana.';
  if (/edad/.test(m)) return 'Hay que tener al menos 16 años para usar Banderín Social.';
  if (/plazas/.test(m)) return 'La partida ya está completa.';
  if (/fecha/.test(m)) return 'La fecha tiene que estar entre hoy y dentro de 6 meses.';
  if (/hcp/.test(m)) return 'El hándicap mínimo no puede ser mayor que el máximo.';
  if (/^perfil:/.test(m)) return 'Primero crea tu perfil de jugador.';
  if (/foto/i.test(m)) return /^No se/.test(m) ? m : 'No se ha podido guardar la foto. Prueba con otra.';
  if (/permission denied|row-level security/i.test(m)) return 'No se ha podido guardar. Recarga la página e inténtalo de nuevo; si sigue, escríbenos.';
  if (/whatsapp/.test(m)) return 'El número de WhatsApp no parece válido.';
  if (/email/.test(m)) return 'El correo no parece válido.';
  if (/duplicate|unique/.test(m)) return 'Eso ya está hecho.';
  if (/Invalid login/.test(m)) return 'Correo o contraseña incorrectos.';
  if (/Email not confirmed/.test(m)) return 'Confirma tu correo antes de entrar (revisa la bandeja de entrada).';
  return 'No se ha podido completar. Inténtalo de nuevo.';
}
const isMissing = e => e && (/PGRST20[25]|42P01|42883|does not exist|Could not find/.test((e.code || '') + ' ' + (e.message || '')));
function needReal(msg) {
  if (!DEMO) return false;
  if (NOSQL) toast('La base de datos de Social aún no está preparada.');
  else openLogin(msg || 'Entra con tu cuenta de Banderín para hacerlo de verdad.');
  return true;
}

// ───────── Datos de ejemplo (vista previa) ─────────
const DEMOD = (() => {
  const clubsBy = p => [...CLUBS].filter(([k, v]) => v === p && k.length <= 30 && !/\bS\.? ?A\.?$|S\.L\.?$/i.test(k) && /golf|club/i.test(k)).map(([k]) => k);
  const mad = clubsBy('Madrid'), mal = clubsBy('Málaga'), bcn = clubsBy('Barcelona');
  const c = (arr, i, f) => arr[i % (arr.length || 1)] || f;
  const U = [
    { user_id: 'd1', nombre: 'Lucía Martín', hcp: 14.2, provincia: 'Madrid', campos: [c(mad, 0, 'Club de Campo Villa de Madrid'), c(mad, 3, 'Golf Olivar de la Hinojosa')], visible: true, bio: 'Juego los sábados por la mañana. Me encantan los scrambles y los torneos benéficos.' },
    { user_id: 'd2', nombre: 'Javier Ruiz', hcp: 22.5, provincia: 'Madrid', campos: [c(mad, 1, 'Golf Park')], bio: 'Empecé hace dos años. Busco gente con paciencia y buen humor.' },
    { user_id: 'd3', nombre: 'Marta Pons', hcp: 8.1, provincia: 'Barcelona', campos: [c(bcn, 0, 'Real Club de Golf El Prat')], bio: 'Competición amateur. Siempre con ganas de un fourball.' },
    { user_id: 'd4', nombre: 'Íñigo Sáez', hcp: 31.0, provincia: 'Málaga', campos: [c(mal, 0, 'Golf Torrequebrada')], bio: 'Recién llegado a la Costa del Sol. ¿Alguien para una partida entre semana?' },
    { user_id: 'd5', nombre: 'Carmen López', hcp: 17.8, provincia: 'Madrid', campos: [c(mad, 2, 'La Herrería')], bio: '' },
    { user_id: 'd6', nombre: 'Pablo Gil', hcp: 11.4, provincia: 'Málaga', campos: [c(mal, 2, 'Los Naranjos')], bio: 'Hándicap bajando. Torneos por parejas siempre.' },
  ];
  const par = PAREJAS[0];
  const P = [
    { id: 'p1', autor: 'd1', campo: c(mad, 0, 'Club de Campo Villa de Madrid'), provincia: 'Madrid', fecha: weekend()[0], hora: '09:30:00', tipo: 'partida', plazas: 3, hcp_min: 10, hcp_max: 28, precio: 85, nota: 'Partida tranquila de 18 hoyos. Salimos a las 9:30 y después caña en el bar del club.', solo_amigos: false, cerrada: false, ok: 1 },
    par ? { id: 'p2', autor: 'd6', campo: par.club, provincia: par.prov, fecha: par.s, hora: null, tipo: 'torneo', torneo: par.n, torneo_url: safeUrl(par.url), plazas: 1, hcp_min: null, hcp_max: 24, precio: 60, nota: 'Busco pareja para este torneo. Me da igual el hándicap si te lo tomas con ganas.', solo_amigos: false, cerrada: false, ok: 0 } : null,
    { id: 'p3', autor: 'd2', campo: c(mad, 1, 'Golf Park'), provincia: 'Madrid', fecha: addDays(3), hora: '17:00:00', tipo: 'partida', plazas: 2, hcp_min: 18, hcp_max: 36, precio: 25, nota: 'Nueve hoyos al salir del trabajo. Nivel principiante, sin presión.', solo_amigos: false, cerrada: false, ok: 1 },
    { id: 'p4', autor: 'd3', campo: c(bcn, 0, 'Real Club de Golf El Prat'), provincia: 'Barcelona', fecha: addDays(9), hora: '08:40:00', tipo: 'partida', plazas: 3, hcp_min: null, hcp_max: 15, precio: 110, nota: 'Fourball con apuesta amistosa. Hándicap hasta 15.', solo_amigos: false, cerrada: false, ok: 2 },
    { id: 'p5', autor: 'd4', campo: c(mal, 0, 'Golf Torrequebrada'), provincia: 'Málaga', fecha: addDays(5), hora: '10:00:00', tipo: 'partida', plazas: 2, hcp_min: null, hcp_max: null, precio: 70, nota: 'Cualquier nivel. Yo pongo el buen rollo.', solo_amigos: false, cerrada: false, ok: 0 },
  ].filter(Boolean);
  return { U, P };
})();
const demoP = id => DEMOD.U.find(u => u.user_id === id);

// ───────── Acceso a datos ─────────
const PCOLS = 'user_id,nombre,usuario,verificado,hcp,provincia,campos,bio,visible,creado,foto';
// Fotos de perfil: almacén privado, enlaces firmados que caducan en 2 h (se renuevan al recargar).
const FOTO = new Map();
async function firmar(rows) {
  const paths = [...new Set((rows || []).map(r => r && r.foto).filter(f => f && !FOTO.has(f)))];
  if (!paths.length || !SB) return rows;
  try { const { data } = await SB.storage.from('avatares').createSignedUrls(paths, 7200); (data || []).forEach(d => { if (d && d.signedUrl) FOTO.set(d.path, d.signedUrl); }); } catch (e) { }
  return rows;
}
const MCOLS = 'id,autor,campo,provincia,fecha,hora,tipo,torneo,torneo_url,plazas,hcp_min,hcp_max,nota,solo_amigos,cerrada,creado,precio,oculta';
// Precio por jugador (green fee o inscripción). 0 = no cuesta nada; vacío en partidas antiguas.
const precioTxt = p => p.precio == null ? '' : +p.precio === 0 ? 'Sin coste' : p.precio + ' € / jugador';
async function q(p) { const { data, error } = await p; if (error) throw error; return data; }
async function perfilesDe(ids) {
  ids = [...new Set(ids.filter(Boolean))]; if (!ids.length) return new Map();
  const rows = await firmar(await q(SB.from('social_perfiles').select(PCOLS).in('user_id', ids)));
  return new Map(rows.map(r => [r.user_id, r]));
}
async function partidas() {
  if (DEMO) return DEMOD.P.map(p => ({ ...p, autorP: demoP(p.autor), ocupadas: p.ok, mia: false, yo: null }));
  const rows = await q(SB.from('social_partidas').select(MCOLS).gte('fecha', TODAY).order('fecha').order('hora', { nullsFirst: true }).limit(200));
  const ids = rows.map(r => r.id);
  const sol = ids.length ? await q(SB.from('social_solicitudes').select('partida,jugador,estado').in('partida', ids)) : [];
  const prof = await perfilesDe(rows.map(r => r.autor));
  return rows.filter(r => prof.has(r.autor)).map(r => ({ ...r, autorP: prof.get(r.autor),
    ocupadas: sol.filter(s => s.partida === r.id && s.estado === 'aceptada').length,
    pendientes: sol.filter(s => s.partida === r.id && s.estado === 'pendiente').length,
    mia: ME && r.autor === ME.id, yo: ME ? (sol.find(s => s.partida === r.id && s.jugador === ME.id) || null) : null }));
}
async function partida(id) {
  if (DEMO) {
    const p = DEMOD.P.find(x => x.id === id); if (!p) return null;
    const acc = DEMOD.U.filter(u => u.user_id !== p.autor).slice(0, p.ok);
    return { ...p, autorP: demoP(p.autor), ocupadas: p.ok, sol: acc.map(u => ({ jugador: u.user_id, estado: 'aceptada', p: u })), contactos: new Map(), yo: null, mia: false };
  }
  const p = (await q(SB.from('social_partidas').select(MCOLS).eq('id', id).limit(1)))[0]; if (!p) return null;
  const sol = await q(SB.from('social_solicitudes').select('partida,jugador,mensaje,estado,creado').eq('partida', id).order('creado'));
  const prof = await perfilesDe([p.autor, ...sol.map(s => s.jugador)]);
  const cids = [p.autor, ...sol.filter(s => s.estado === 'aceptada').map(s => s.jugador)].filter(x => x !== ME.id);
  const cont = cids.length ? await q(SB.from('social_contacto').select('user_id,whatsapp,email').in('user_id', cids)) : [];
  return { ...p, autorP: prof.get(p.autor), sol: sol.map(s => ({ ...s, p: prof.get(s.jugador) })).filter(s => s.p),
    ocupadas: sol.filter(s => s.estado === 'aceptada').length, contactos: new Map(cont.map(c => [c.user_id, c])),
    mia: p.autor === ME.id, yo: sol.find(s => s.jugador === ME.id) || null };
}
async function jugadores(f) {
  if (DEMO) return DEMOD.U;
  let qq = SB.from('social_perfiles').select(PCOLS).eq('visible', true).neq('user_id', ME.id).order('actualizado', { ascending: false }).limit(100);
  if (f.prov) qq = qq.eq('provincia', f.prov);
  if (f.nombre) qq = qq.ilike('nombre', '%' + f.nombre.replace(/[%_,()]/g, '') + '%');
  return firmar(await q(qq));
}
async function amistades() {
  if (DEMO) return { amigos: DEMOD.U.slice(0, 2), recibidas: [DEMOD.U[3]], enviadas: [] };
  const rows = await q(SB.from('social_amistades').select('de,para,estado,creado'));
  const other = r => r.de === ME.id ? r.para : r.de;
  const prof = await perfilesDe(rows.map(other));
  const pick = f => rows.filter(f).map(r => prof.get(other(r))).filter(Boolean);
  return { rows, amigos: pick(r => r.estado === 'aceptada'), recibidas: pick(r => r.estado === 'pendiente' && r.para === ME.id), enviadas: pick(r => r.estado === 'pendiente' && r.de === ME.id) };
}
async function jugador(id) {
  if (DEMO) { const p = demoP(id); return p && { p, c: null, rel: 'nada', partidas: DEMOD.P.filter(x => x.autor === id) }; }
  const p = (await firmar(await q(SB.from('social_perfiles').select(PCOLS).eq('user_id', id).limit(1))))[0]; if (!p) return null;
  const c = (await q(SB.from('social_contacto').select('user_id,whatsapp,email,publico').eq('user_id', id).limit(1)))[0] || null;
  const am = id === ME.id ? [] : await q(SB.from('social_amistades').select('de,para,estado').or(`and(de.eq.${ME.id},para.eq.${id}),and(de.eq.${id},para.eq.${ME.id})`));
  const a = am[0]; const rel = !a ? 'nada' : a.estado === 'aceptada' ? 'amigos' : a.de === ME.id ? 'enviada' : 'recibida';
  const ps = await q(SB.from('social_partidas').select(MCOLS).eq('autor', id).gte('fecha', TODAY).order('fecha').limit(10));
  return { p, c, rel, partidas: ps };
}
async function estado() {
  EST = null; MYP = null; MYC = null;
  if (!ME) return;
  const { data, error } = await SB.rpc('social_mi_estado');
  if (error) { if (isMissing(error)) { NOSQL = true; return; } throw error; }
  NOSQL = false; EST = data;
  if (EST.perfil) {
    MYP = (await firmar(await q(SB.from('social_perfiles').select(PCOLS).eq('user_id', ME.id).limit(1))))[0] || null;
    MYC = (await q(SB.from('social_contacto').select('user_id,whatsapp,email,publico').eq('user_id', ME.id).limit(1)))[0] || null;
  }
  const r = await SB.rpc('social_cifras', { u: ME.id });
  RED = !r.error; MYX = r.data || null; PRIV = !!(MYX && MYX.privado);
}
async function badges() {
  const dj = $('#dotJ'), dm = $('#dotM'); dj.hidden = dm.hidden = true;
  if (DEMO || !ME || NOSQL) return;
  try {
    const r = RED ? await q(SB.from('social_seguir').select('seguidor').eq('seguido', ME.id).eq('estado', 'pendiente'))
      : await q(SB.from('social_amistades').select('de').eq('para', ME.id).eq('estado', 'pendiente'));
    if (r.length) { dj.hidden = false; dj.textContent = r.length; }
    const mine = await q(SB.from('social_partidas').select('id').eq('autor', ME.id).gte('fecha', TODAY));
    if (mine.length) {
      const s = await q(SB.from('social_solicitudes').select('partida').in('partida', mine.map(m => m.id)).eq('estado', 'pendiente'));
      if (s.length) { dm.hidden = false; dm.textContent = s.length; }
    }
  } catch (e) { /* sin avisos */ }
}

// ───────── Cabecera ─────────
function chrome() { document.body.classList.toggle('logged', !!ME); document.body.classList.toggle('red', RED); }
document.addEventListener('click', e => { if (e.target.closest('[data-login]')) { e.preventDefault(); openLogin(); } });
{ const th = $('#theme'); if (th) th.onclick = () => { const r = document.documentElement, dark = r.dataset.theme ? r.dataset.theme === 'dark' : matchMedia('(prefers-color-scheme:dark)').matches; r.dataset.theme = dark ? 'light' : 'dark';
  try { if (localStorage.getItem('banderin.tema') !== null) localStorage.setItem('banderin.tema', JSON.stringify(r.dataset.theme)); } catch (e) { } }; }

// ───────── Entrar ─────────
function openLogin(msg) {
  openSheet(`<h2 id="sheetT">Entra en Banderín</h2><p class="sub">${esc(msg || 'Usa la misma cuenta que en banderin.es.')}</p>
  <form id="lf"><label class="field"><span>Correo</span><input class="in" type="email" name="e" autocomplete="email" required></label>
  <label class="field"><span>Contraseña</span><input class="in" type="password" name="p" autocomplete="current-password" required minlength="6"></label>
  <p class="err" id="lerr" hidden></p><button class="btn primary block" type="submit">Entrar</button></form>
  <div class="more smore"><a href="https://banderin.es/#perfil" target="_blank" rel="noopener">Crear una cuenta</a><a href="https://banderin.es/#perfil" target="_blank" rel="noopener">He olvidado la contraseña</a></div>`, s => {
    s.querySelector('#lf').addEventListener('submit', async e => {
      e.preventDefault(); const f = e.target, btn = f.querySelector('button'); btn.disabled = true;
      const tk = window.botToken ? await window.botToken() : '';
      const { error } = await SB.auth.signInWithPassword({ email: f.e.value.trim(), password: f.p.value, options: tk ? { captchaToken: tk } : {} });
      btn.disabled = false;
      if (error) { const er = s.querySelector('#lerr'); er.hidden = false; er.textContent = errMsg(error); return; }
      closeSheet();
    });
  });
}

// ───────── Vistas ─────────
function setTab(t) { document.querySelectorAll('.subnav a').forEach(a => { const on = a.dataset.tab === t; a.classList.toggle('on', on); if (on) a.setAttribute('aria-current', 'page'); else a.removeAttribute('aria-current'); }); const f = $('#fab'); if (f) f.hidden = !ME || NOSQL || !MYP || t === 'publicar' || t === 'perfil' || /^#(partida|jugador)\//.test(location.hash); }
const skel = n => '<div class="list" aria-busy="true">' + '<div class="skel"></div>'.repeat(n) + '</div>';
const backBtn = () => `<button class="back" data-back>${I.back}Volver</button>`;
document.addEventListener('click', e => { if (e.target.closest('[data-back]')) { e.preventDefault(); history.length > 1 ? history.back() : (location.hash = '#partidas'); } });

function matchCard(p) {
  const a = p.autorP || {}, n = p.plazas, on = Math.min(p.ocupadas || 0, n);
  const st = p.mia ? `<span class="tag gold">Tuya${p.pendientes ? ' · ' + p.pendientes + ' solicitud' + (p.pendientes > 1 ? 'es' : '') : ''}</span>` :
    p.yo ? (p.yo.estado === 'aceptada' ? '<span class="tag">Estás dentro</span>' : p.yo.estado === 'pendiente' ? '<span class="tag mute">Solicitud enviada</span>' : '') : '';
  return `<a class="match glass" href="#partida/${esc(p.id)}">${dateBox(p.fecha, p.hora)}<div>
    <div style="display:flex;gap:6px;align-items:center;flex-wrap:wrap;margin-bottom:4px">${p.tipo === 'torneo' ? '<span class="tag gold">Busca pareja · Torneo</span>' : '<span class="tag">Partida</span>'}${p.oculta ? '<span class="tag mute">Solo para ti</span>' : p.solo_amigos ? `<span class="tag mute">${RED ? 'Solo mutuos' : 'Solo amigos'}</span>` : ''}${st}</div>
    <h3>${esc(p.tipo === 'torneo' && p.torneo ? p.torneo : p.campo)}</h3>
    <div class="meta"><span>${esc(p.tipo === 'torneo' ? p.campo : (p.provincia || ''))}</span><span>Hándicap: ${esc(hcpRange(p))}</span>${p.precio != null ? `<span>${esc(precioTxt(p))}</span>` : ''}</div>
    <div class="foot"><span class="who">${av(a)}<span>${esc(a.nombre || '')}</span><span class="hcp" style="font-weight:600;color:var(--muted)">${hcpTxt(a.hcp)}</span></span>${seats(n, on)}</div></div></a>`;
}

async function vPartidas() {
  setTab('partidas');
  const nombre = MYP ? MYP.nombre.split(' ')[0] : '';
  view.innerHTML = `<section class="shero"><p class="eb">Banderín Social</p><h1>${nombre ? 'Hola, ' + esc(nombre) + '.<br>' : ''}¿Con quién juegas?</h1>
    <p>Únete a una partida, busca pareja para un torneo o publica la tuya y deja que te encuentren.</p>
    <div class="acts"><a class="btn gold" href="#publicar">${I.plus}Publicar partida</a><a class="btn ghost" href="#jugadores">Ver jugadores</a></div></section>
    ${PAREJAS.length ? `<div class="sec"><h2>Torneos por parejas</h2><a href="https://banderin.es/#lista" target="_blank" rel="noopener">Ver todos</a></div>
    <p class="lede">¿Te falta pareja? Publícalo y que te encuentren.</p>
    <div class="rail">${PAREJAS.slice(0, 10).map((t, i) => `<div class="tcard glass"><span class="tag gold" style="align-self:flex-start">${esc(when(t.s))}</span><h4>${esc(t.n)}</h4><p>${esc(t.club)} · ${esc(t.prov)}</p><a class="btn soft sm" href="#publicar/t/${esc(tid(t))}">Busco pareja</a></div>`).join('')}</div>` : ''}
    <div class="sec"><h2>Partidas abiertas</h2></div>
    <div class="filters" role="group" aria-label="Filtros">
      <select class="pill" id="fprov" aria-label="Provincia"><option value="">Toda España</option>${PROVS.map(p => `<option${FIL.prov === p ? ' selected' : ''}>${esc(p)}</option>`).join('')}</select>
      <button class="pill" data-c="finde" aria-pressed="${FIL.cuando === 'finde'}">Este finde</button>
      <button class="pill" data-c="semana" aria-pressed="${FIL.cuando === 'semana'}">7 días</button>
      <button class="pill" data-t="torneo" aria-pressed="${FIL.tipo === 'torneo'}">Busca pareja</button>
      ${MYP && MYP.hcp != null ? `<button class="pill" data-h aria-pressed="${FIL.hcp}">Mi hándicap</button>` : ''}
    </div><div id="ml">${skel(3)}</div>`;
  view.querySelector('#fprov').onchange = e => { FIL.prov = e.target.value; draw(); };
  view.querySelectorAll('[data-c]').forEach(b => b.onclick = () => { FIL.cuando = FIL.cuando === b.dataset.c ? 'todas' : b.dataset.c; vPartidas(); });
  view.querySelectorAll('[data-t]').forEach(b => b.onclick = () => { FIL.tipo = FIL.tipo ? '' : 'torneo'; vPartidas(); });
  view.querySelectorAll('[data-h]').forEach(b => b.onclick = () => { FIL.hcp = !FIL.hcp; vPartidas(); });
  let all = [];
  try { all = await partidas(); } catch (e) { $('#ml').innerHTML = `<div class="empty"><b>No se han podido cargar las partidas.</b>${esc(errMsg(e))}</div>`; return; }
  function draw() {
    const [s, d] = weekend(), wk = addDays(7);
    const L = all.filter(p => (!FIL.prov || p.provincia === FIL.prov) && (FIL.cuando !== 'finde' || (p.fecha >= s && p.fecha <= d)) && (FIL.cuando !== 'semana' || p.fecha <= wk)
      && (!FIL.tipo || p.tipo === FIL.tipo) && (!FIL.hcp || !MYP || ((p.hcp_min == null || MYP.hcp >= p.hcp_min) && (p.hcp_max == null || MYP.hcp <= p.hcp_max))) && !p.cerrada);
    $('#ml').innerHTML = L.length ? '<div class="list">' + L.map(matchCard).join('') + '</div>' :
      `<div class="empty glass panel"><b>${all.length ? 'Ninguna partida con estos filtros.' : 'Todavía no hay partidas.'}</b>${all.length ? 'Prueba a quitar alguno.' : 'Sé el primero: publica una y compártela con tus amigos.'}<br><a class="btn primary" href="#publicar">${I.plus}Publicar partida</a></div>`;
  }
  draw();
}

async function vPartida(id) {
  setTab('partidas');
  view.innerHTML = backBtn() + skel(2);
  let p; try { p = await partida(id); } catch (e) { view.innerHTML = backBtn() + `<div class="empty"><b>No se ha podido cargar.</b>${esc(errMsg(e))}</div>`; return; }
  if (!p && DEMO && !NOSQL) { view.innerHTML = backBtn() + `<div class="empty glass panel"><b>Entra para ver esta partida.</b>Las partidas solo las ven los jugadores con cuenta de Banderín.<br><button class="btn primary" data-login>Entrar</button></div>`; return; }
  if (!p) { view.innerHTML = backBtn() + `<div class="empty glass panel"><b>Esta partida ya no existe.</b>Puede que la hayan borrado o que no tengas acceso.<br><a class="btn primary" href="#partidas">Ver partidas</a></div>`; return; }
  if (RED) { let t = null; try { const r = await SB.rpc('social_tarjeta', { pid: id }); t = r.data; } catch (e) { }
    if (t && t.juego && t.juego.terminada) return vPublicacion(p, t); }
  const a = p.autorP || {}, n = p.plazas, on = Math.min(p.ocupadas, n), full = on >= n;
  const acc = p.sol.filter(s => s.estado === 'aceptada'), pend = p.sol.filter(s => s.estado === 'pendiente');
  const contactBtns = (c) => c && (c.whatsapp || c.email) ? `<div class="contact">${c.whatsapp ? `<a class="btn primary sm" href="https://wa.me/${esc(waNum(c.whatsapp))}" target="_blank" rel="noopener">${I.wa}WhatsApp</a>` : ''}${c.email ? `<a class="btn soft sm" href="mailto:${esc(c.email)}">${I.mail}Correo</a>` : ''}</div>` : '';
  const pRow = (s, extra = '') => `<div class="row">${av(s.p, 'm')}<a class="grow" href="#jugador/${esc(s.jugador)}"><b>${esc(s.p.nombre)}</b><span>Hándicap ${hcpTxt(s.p.hcp)}${s.p.provincia ? ' · ' + esc(s.p.provincia) : ''}</span>${s.mensaje && s.estado === 'pendiente' ? `<span style="display:block;color:var(--ink);margin-top:2px">“${esc(s.mensaje)}”</span>` : ''}</a>${extra}</div>`;
  let cta = '';
  if (p.mia) cta = `<button class="btn ghost" data-share>${I.share}Compartir</button><button class="btn ${p.cerrada ? 'primary' : 'soft'}" data-close-m>${p.cerrada ? 'Reabrir' : 'Cerrar partida'}</button>`;
  else if (!p.yo) cta = `<button class="btn ghost" data-share aria-label="Compartir">${I.share}</button><button class="btn primary" data-join ${full || p.cerrada ? 'disabled' : ''}>${full ? 'Partida completa' : p.cerrada ? 'Cerrada' : p.tipo === 'torneo' ? 'Quiero ser tu pareja' : 'Pedir unirme'}</button>`;
  else if (p.yo.estado === 'pendiente') cta = `<button class="btn ghost" data-leave>Retirar solicitud</button><button class="btn soft" disabled>Solicitud enviada</button>`;
  else if (p.yo.estado === 'aceptada') cta = `<button class="btn ghost" data-leave>Salir</button><button class="btn primary" disabled>${I.check}Estás dentro</button>`;
  else cta = `<button class="btn soft" disabled>Esta vez no hay hueco</button>`;
  const yoDentro = p.yo && p.yo.estado === 'aceptada';
  view.innerHTML = backBtn() + `
  <div class="dhead">${dateBox(p.fecha, p.hora)}<div>${p.tipo === 'torneo' ? '<span class="tag gold">Busca pareja · Torneo</span>' : '<span class="tag">Partida</span>'}
    <h1 style="margin-top:6px">${esc(p.tipo === 'torneo' && p.torneo ? p.torneo : p.campo)}</h1>
    <div class="meta" style="color:var(--muted);font-size:14px;margin-top:4px">${esc(when(p.fecha))}${p.hora ? ' · ' + esc(hhmm(p.hora)) : ''}${p.tipo === 'torneo' ? ' · ' + esc(p.campo) : ''}</div></div></div>
  <div class="facts"><div><small>Plazas</small>${seats(n, on)}</div><div><small>Precio</small><b>${esc(precioTxt(p) || 'Sin indicar')}</b></div>
    <div><small>Hándicap</small><b>${esc(hcpRange(p))}</b></div><div><small>Dónde</small><b>${esc(whereOf(p.campo) || p.provincia || '—')}</b></div></div>
  ${p.solo_amigos ? '<p class="lock" style="margin:-6px 0 12px">' + I.lock + (RED ? 'Solo la ve gente que se sigue mutuamente con quien organiza.' : 'Solo la ven tus amigos.') + '</p>' : ''}
  <a class="btn ghost block" style="margin-bottom:8px" href="${esc(mapsUrl(p.campo))}" target="_blank" rel="noopener">Cómo llegar a ${esc(p.campo)}</a>
  ${p.torneo_url ? `<a class="btn ghost block" href="${esc(safeUrl(p.torneo_url))}" target="_blank" rel="noopener">Ver el torneo y la inscripción</a>` : ''}
  ${p.nota ? `<p class="note">${esc(p.nota)}</p>` : ''}
  <div class="panel glass" style="margin-top:14px"><div class="row">${av(a, 'm')}<a class="grow" href="#jugador/${esc(p.autor)}"><b>${esc(a.nombre || '')}</b><span>Organiza · Hándicap ${hcpTxt(a.hcp)}</span></a>${p.mia ? '<span class="tag gold">Tú</span>' : ''}</div>
    ${!p.mia && yoDentro ? contactBtns(p.contactos.get(p.autor)) || '<p class="lock">' + I.lock + 'No ha añadido contacto. Escríbele desde su perfil cuando seáis amigos.</p>' : ''}
    ${acc.map(s => pRow(s)).join('')}
    ${p.mia && acc.length ? acc.map(s => contactBtns(p.contactos.get(s.jugador)) ? `<div style="margin:6px 0 4px 56px">${contactBtns(p.contactos.get(s.jugador))}</div>` : '').join('') : ''}
    ${!acc.length ? `<p class="lede" style="margin:8px 0 0">Aún no se ha unido nadie.</p>` : ''}</div>
  ${RED ? '<div id="reac"></div>' : ''}
  ${p.mia || yoDentro ? '<div id="bjSec"></div>' : ''}
  ${p.mia || yoDentro ? `<div class="sec"><h2>Chat de la partida</h2></div><div class="panel glass chat"><div class="msgs" id="msgs" aria-live="polite"><p class="lede" style="margin:0">Cargando…</p></div><form id="cf" class="cform"><input class="in" id="ct" maxlength="500" placeholder="Escribe un mensaje" autocomplete="off" aria-label="Mensaje"><button class="btn primary" type="submit" aria-label="Enviar">Enviar</button></form><p class="lede" style="margin:8px 0 0;font-size:12px">Solo lo leéis quien organiza y los jugadores aceptados.</p></div>` : `<p class="lock" style="margin:14px 4px 0;color:var(--on-page-m)">${I.lock}<span>El chat de la partida se abre cuando te aceptan.</span></p>`}
  ${p.mia ? `<div class="sec"><h2>Solicitudes${pend.length ? ' <span class="dot">' + pend.length + '</span>' : ''}</h2></div>
    <div class="panel glass">${pend.length ? pend.map(s => pRow(s, `<div style="display:flex;gap:6px"><button class="btn soft sm" data-rej="${esc(s.jugador)}">No</button><button class="btn primary sm" data-acc="${esc(s.jugador)}" ${full ? 'disabled' : ''}>Aceptar</button></div>`)).join('') : '<p class="lede" style="margin:0">Cuando alguien pida unirse, aparecerá aquí. Comparte la partida para que te encuentren.</p>'}</div>` : ''}
  <div class="cta glass">${cta}</div>
  <div class="more smore">${p.mia ? '<button data-del>Borrar partida</button>' : `<button data-report>Denunciar</button><button data-block>Bloquear a ${esc((a.nombre || '').split(' ')[0])}</button>`}</div>`;
  const reload = () => vPartida(id);
  if (RED) reacciones(view.querySelector('#reac'), p);
  if ((p.mia || yoDentro) && window.BJ) window.BJ.seccion(view.querySelector('#bjSec'), p, bjCtx());
  if (p.mia || yoDentro) {
    const names = new Map([[p.autor, a], ...p.sol.map(x => [x.jugador, x.p])]); let last = 0, first = true;
    const box = view.querySelector('#msgs');
    const pull = async () => {
      if (!document.body.contains(box)) { clearInterval(CHAT); return; }
      let rows; try { rows = await q(SB.from('social_mensajes').select('id,autor,texto,creado').eq('partida', p.id).gt('id', last).order('id').limit(200)); } catch (e) { if (first) box.innerHTML = '<p class="lede" style="margin:0">El chat no está disponible todavía.</p>'; return; }
      if (first) { box.innerHTML = rows.length ? '' : '<p class="lede" id="nomsg" style="margin:0">Aún no hay mensajes. Rompe el hielo: hora, punto de encuentro, buggy…</p>'; first = false; }
      if (!rows.length) return;
      const nm = box.querySelector('#nomsg'); if (nm) nm.remove();
      box.insertAdjacentHTML('beforeend', rows.map(m => { const me = m.autor === ME.id, w = names.get(m.autor) || {}; const d = new Date(m.creado);
        return `<div class="msg${me ? ' me' : ''}">${me ? '' : `<b>${esc((w.nombre || 'Jugador').split(' ')[0])}</b>`}<span>${esc(m.texto)}</span><time>${isNaN(d) ? '' : pad(d.getHours()) + ':' + pad(d.getMinutes())}</time></div>`; }).join(''));
      last = rows[rows.length - 1].id; box.scrollTop = box.scrollHeight;
    };
    clearInterval(CHAT); pull(); CHAT = setInterval(() => { if (!document.hidden) pull(); }, 7000);
    view.querySelector('#cf').onsubmit = async e => { e.preventDefault(); const i = view.querySelector('#ct'), txt = i.value.trim(); if (!txt) return; i.value = '';
      try { await q(SB.from('social_mensajes').insert({ partida: p.id, texto: txt })); pull(); } catch (er) { i.value = txt; toast(errMsg(er)); } };
  }
  view.querySelectorAll('[data-share]').forEach(b => b.onclick = () => share(`${p.tipo === 'torneo' ? 'Busco pareja: ' + (p.torneo || p.campo) : 'Partida en ' + p.campo} · ${when(p.fecha)}`, location.origin + '/social/#partida/' + p.id));
  const on1 = (sel, fn) => { const b = view.querySelector(sel); if (b) b.onclick = fn; };
  on1('[data-join]', () => { if (needReal()) return; if (!MYP) return askProfile();
    openSheet(`<h2 id="sheetT">${p.tipo === 'torneo' ? 'Ofrécete como pareja' : 'Pedir unirme'}</h2><p class="sub">${esc(a.nombre)} verá tu nombre y tu hándicap, y decidirá. Tu contacto solo se comparte si te acepta.</p>
      <label class="field"><span>Mensaje (opcional)</span><textarea class="in" id="jm" maxlength="200" placeholder="Hola, juego los sábados y tengo hándicap ${hcpTxt(MYP.hcp)}…"></textarea></label>
      <button class="btn primary block" id="jgo">Enviar solicitud</button>`, s => s.querySelector('#jgo').onclick = async () => {
        try { await q(SB.from('social_solicitudes').insert({ partida: p.id, jugador: ME.id, mensaje: s.querySelector('#jm').value.trim() || null })); closeSheet(); toast('Solicitud enviada'); reload(); } catch (e) { toast(errMsg(e)); } }); });
  on1('[data-leave]', async () => { if (needReal()) return; try { await q(SB.from('social_solicitudes').delete().eq('partida', p.id).eq('jugador', ME.id)); toast('Hecho'); reload(); } catch (e) { toast(errMsg(e)); } });
  view.querySelectorAll('[data-acc],[data-rej]').forEach(b => b.onclick = async () => {
    const acc = !!b.dataset.acc, j = b.dataset.acc || b.dataset.rej;
    try { await q(SB.from('social_solicitudes').update({ estado: acc ? 'aceptada' : 'rechazada' }).eq('partida', p.id).eq('jugador', j)); toast(acc ? '¡Aceptado! Ya podéis contactar.' : 'Rechazada'); reload(); badges(); } catch (e) { toast(errMsg(e)); } });
  on1('[data-close-m]', async () => { try { await q(SB.from('social_partidas').update({ cerrada: !p.cerrada }).eq('id', p.id)); reload(); } catch (e) { toast(errMsg(e)); } });
  on1('[data-del]', () => confirmSheet('¿Borrar la partida?', 'Se borran también las solicitudes. No se puede deshacer.', 'Borrar', async () => {
    try { await q(SB.from('social_partidas').delete().eq('id', p.id)); toast('Partida borrada'); location.hash = '#mias'; } catch (e) { toast(errMsg(e)); } }));
  on1('[data-report]', () => report(p.autor, p.id));
  on1('[data-block]', () => block(p.autor, a.nombre));
}
const waNum = w => { let d = String(w).replace(/\D/g, ''); if (d.length === 9) d = '34' + d; return d; };
async function share(text, url) {
  try { if (navigator.share) { await navigator.share({ title: 'Banderín Social', text, url }); return; } } catch (e) { if (e && e.name === 'AbortError') return; }
  try { await navigator.clipboard.writeText(text + ' ' + url); toast('Enlace copiado'); } catch (e) { location.href = 'https://wa.me/?text=' + encodeURIComponent(text + ' ' + url); }
}
function confirmSheet(t, sub, ok, fn, danger = true) {
  openSheet(`<h2 id="sheetT">${esc(t)}</h2><p class="sub">${esc(sub)}</p><div style="display:flex;gap:8px"><button class="btn ghost" style="flex:1" data-close>Cancelar</button><button class="btn ${danger ? 'primary' : 'primary'}" style="flex:1;${danger ? 'background:var(--crit);color:#fff' : ''}" id="cok">${esc(ok)}</button></div>`,
    s => s.querySelector('#cok').onclick = () => { closeSheet(); fn(); });
}
function report(uid, pid) {
  if (needReal()) return;
  const M = [['acoso', 'Acoso o insultos'], ['spam', 'Spam o publicidad'], ['suplantacion', 'Suplanta a otra persona'], ['contenido', 'Contenido inapropiado'], ['menor', 'Riesgo para un menor'], ['otro', 'Otro motivo']];
  openSheet(`<h2 id="sheetT">Denunciar</h2><p class="sub">Lo revisamos nosotros. La otra persona no sabrá quién ha denunciado.</p>
    <div class="choice" style="flex-direction:column">${M.map(([k, v], i) => `<label style="min-width:100%"><input type="radio" name="rm" value="${k}"${i ? '' : ' checked'}><span>${v}</span></label>`).join('')}</div>
    <label class="field" style="margin-top:12px"><span>Cuéntanos qué ha pasado (opcional)</span><textarea class="in" id="rt" maxlength="500"></textarea></label>
    <button class="btn primary block" id="rgo">Enviar denuncia</button>`, s => s.querySelector('#rgo').onclick = async () => {
      try { await q(SB.from('social_denuncias').insert({ contra: uid, partida: pid || null, motivo: s.querySelector('input[name=rm]:checked').value, texto: s.querySelector('#rt').value.trim() || null }));
        closeSheet(); toast('Gracias. Lo revisaremos.'); } catch (e) { toast(errMsg(e)); } });
}
function block(uid, nombre) {
  if (needReal()) return;
  confirmSheet('¿Bloquear a ' + (nombre || 'este jugador') + '?', 'Dejaréis de ver vuestros perfiles y partidas, y se borran la amistad y las solicitudes entre vosotros. Puedes desbloquearlo desde tu perfil.', 'Bloquear', async () => {
    try { await q(SB.from('social_bloqueos').insert({ quien: ME.id, a_quien: uid })); toast('Bloqueado'); location.hash = '#partidas'; } catch (e) { toast(errMsg(e)); } });
}
function askProfile() { toast('Primero crea tu perfil de jugador'); location.hash = '#perfil/editar'; }

function vPublicar(arg) {
  setTab('publicar');
  if (DEMO) { view.innerHTML = `<section class="shero"><p class="eb">Publicar</p><h1>Publica tu partida.</h1><p>Elige campo, día y plazas. Los jugadores te piden unirse y tú decides.</p><div class="acts"><button class="btn gold" data-login>Entrar para publicar</button></div></section>${demoForm()}`; return; }
  if (!MYP) { view.innerHTML = `<div class="empty glass panel" style="margin-top:14px"><b>Primero, tu perfil de jugador.</b>Así los demás saben con quién van a jugar.<br><a class="btn primary" href="#perfil/editar">Crear mi perfil</a></div>`; return; }
  const t = arg && arg.startsWith('t/') ? TT.find(x => tid(x) === arg.slice(2)) : null;
  view.innerHTML = `<div class="sec" style="margin-top:18px"><h2>Publicar partida</h2></div>
  <form id="pf" class="panel glass" novalidate>
    <div class="field"><span>¿Qué buscas?</span><div class="choice"><label><input type="radio" name="tipo" value="partida"${t ? '' : ' checked'}><span>Gente para jugar</span></label><label><input type="radio" name="tipo" value="torneo"${t ? ' checked' : ''}><span>Pareja para un torneo</span></label></div></div>
    <div id="tsel" ${t ? '' : 'hidden'} class="field"><span>Torneo</span><input class="in" id="tq" placeholder="Busca por nombre o club" autocomplete="off" value="${t ? esc(t.n) : ''}"><div class="sugg glass" id="ts" hidden></div><small id="tinfo">${t ? esc(t.club + ' · ' + when(t.s)) : 'Los torneos por parejas salen primero.'}</small></div>
    <div class="field"><span>Campo</span><input class="in" name="campo" id="campo" required maxlength="80" placeholder="Escribe el club o la localidad" autocomplete="off" value="${t ? esc(t.club) : ''}"><div class="sugg glass" id="ps" hidden></div><small id="pwhere">${t && whereOf(t.club) ? esc(whereOf(t.club)) : 'Elige el club de la lista y sabremos dónde está.'}</small></div>
    <div class="two"><label class="field"><span>Día</span><input class="in" type="date" name="fecha" required min="${TODAY}" max="${addDays(180)}" value="${t ? esc(t.s) : weekend()[0]}"></label>
      <label class="field"><span>Hora <small style="display:inline;color:var(--muted)">(opcional)</small></span><input class="in" type="time" name="hora" step="300"></label></div>
    <div class="field"><span>¿Cuántos buscas?</span><div class="choice">${[1, 2, 3].map(n => `<label><input type="radio" name="plazas" value="${n}"${n === (t ? 1 : 3) ? ' checked' : ''}><span>${n} ${n === 1 ? 'jugador' : 'jugadores'}</span></label>`).join('')}</div></div>
    <div class="field"><span>Hándicap que buscas <small style="display:inline;color:var(--muted)">(opcional)</small></span><div class="two"><input class="in" type="number" name="hmin" step="0.1" min="-10" max="54" placeholder="Desde"><input class="in" type="number" name="hmax" step="0.1" min="-10" max="54" placeholder="Hasta"></div></div>
    <label class="field"><span>Precio por jugador</span><div class="eur"><input class="in" type="number" name="precio" required min="0" max="2000" step="1" inputmode="numeric" placeholder="Ej.: 65"><b>€</b></div><small>Lo que paga cada uno: green fee, buggy si va incluido o la inscripción del torneo. Pon 0 si no cuesta nada.</small></label>
    <label class="field"><span>Nota</span><textarea class="in" name="nota" maxlength="280" placeholder="Ritmo de juego, si vais en buggy, tercer tiempo…"></textarea></label>
    <div class="switch"><div><b>${RED ? 'Solo gente que sigo y me sigue' : 'Solo para mis amigos'}</b><small>Si no, la ve cualquier jugador con cuenta${RED && PRIV ? ' que te siga' : ''}.</small></div><input type="checkbox" name="am" aria-label="${RED ? 'Solo gente que sigo y me sigue' : 'Solo para mis amigos'}"></div>
    <p class="err" id="perr" hidden></p>
    <button class="btn primary block" type="submit" style="margin-top:14px">Publicar</button>
  </form>`;
  const f = view.querySelector('#pf'); let tor = t;
  f.querySelectorAll('input[name=tipo]').forEach(r => r.onchange = () => { f.querySelector('#tsel').hidden = f.tipo.value !== 'torneo'; if (f.tipo.value === 'torneo') f.plazas.value = '1'; });
  const ci = f.querySelector('#campo'), ps = f.querySelector('#ps'), pw = f.querySelector('#pwhere');
  const setWhere = () => { const w = whereOf(ci.value.trim()); pw.textContent = w ? w : (ci.value.trim() ? 'No lo tenemos en la lista: se publicará con tu provincia.' : 'Elige el club de la lista y sabremos dónde está.'); };
  ci.oninput = () => { const L = findClubs(ci.value); ps.hidden = !L.length; ps.innerHTML = clubSugg(L); setWhere(); };
  ps.onclick = e => { const b = e.target.closest('[data-c]'); if (!b) return; ci.value = b.dataset.c; ps.hidden = true; setWhere(); };
  const tq = f.querySelector('#tq'), ts = f.querySelector('#ts');
  tq.oninput = () => {
    const s = tq.value.trim().toLowerCase(); if (s.length < 2) { ts.hidden = true; return; }
    const L = TT.filter(x => x.s >= TODAY && (x.n + ' ' + x.club).toLowerCase().includes(s)).sort((a, b) => (b.form === 'Parejas') - (a.form === 'Parejas') || a.s.localeCompare(b.s)).slice(0, 8);
    ts.hidden = !L.length; ts.innerHTML = L.map(x => `<button type="button" data-k="${esc(tid(x))}">${esc(x.n)}<small>${esc(x.club)} · ${esc(when(x.s))}${x.form === 'Parejas' ? ' · Parejas' : ''}</small></button>`).join('');
  };
  ts.onclick = e => { const b = e.target.closest('button'); if (!b) return; tor = TT.find(x => tid(x) === b.dataset.k); tq.value = tor.n; ts.hidden = true; f.campo.value = tor.club; setWhere(); f.fecha.value = tor.s; f.querySelector('#tinfo').textContent = tor.club + ' · ' + when(tor.s); };
  f.onsubmit = async e => {
    e.preventDefault(); const er = f.querySelector('#perr'); er.hidden = true;
    const campo = f.campo.value.trim(), tipo = f.tipo.value;
    const hmin = f.hmin.value === '' ? null : +f.hmin.value, hmax = f.hmax.value === '' ? null : +f.hmax.value;
    const bad = !campo ? 'Escribe el campo.' : !f.fecha.value || f.fecha.value < TODAY ? 'Elige un día a partir de hoy.' : tipo === 'torneo' && !tor ? 'Elige el torneo de la lista.' : hmin != null && hmax != null && hmin > hmax ? 'El hándicap «desde» es mayor que «hasta».' : f.precio.value === '' ? 'Pon el precio por jugador (0 si no cuesta nada).' : !(+f.precio.value >= 0 && +f.precio.value <= 2000) ? 'El precio tiene que estar entre 0 y 2.000 €.' : '';
    if (bad) { er.hidden = false; er.textContent = bad; return; }
    const row = { campo, provincia: CLUBS.get(campo) || (tor && tor.prov) || MYP.provincia || null, fecha: f.fecha.value, hora: f.hora.value || null, tipo, plazas: +f.plazas.value,
      hcp_min: hmin, hcp_max: hmax, nota: f.nota.value.trim() || null, solo_amigos: f.am.checked, precio: Math.round(+f.precio.value),
      torneo: tipo === 'torneo' && tor ? tor.n.slice(0, 160) : null, torneo_url: tipo === 'torneo' && tor ? (safeUrl(tor.url) || null) : null };
    const btn = f.querySelector('[type=submit]'); btn.disabled = true;
    try { const r = await q(SB.from('social_partidas').insert(row).select('id').single()); toast('¡Publicada! Compártela para que te encuentren.'); location.hash = '#partida/' + r.id; }
    catch (e2) { er.hidden = false; er.textContent = errMsg(e2); btn.disabled = false; }
  };
}
function demoForm() {
  return `<div class="panel glass" style="opacity:.75;pointer-events:none" aria-hidden="true"><div class="field"><span>¿Qué buscas?</span><div class="choice"><label><input type="radio" checked><span>Gente para jugar</span></label><label><input type="radio"><span>Pareja para un torneo</span></label></div></div>
  <label class="field"><span>Campo</span><input class="in" value="${esc([...CLUBS.keys()][0] || 'Tu club')}"></label><div class="two"><label class="field"><span>Día</span><input class="in" value="${esc(dow(weekend()[0]) + ' ' + D(weekend()[0]).getDate() + ' ' + mon(weekend()[0]))}"></label><label class="field"><span>Hora</span><input class="in" value="09:30"></label></div>
  <div class="field"><span>¿Cuántos buscas?</span><div class="choice"><label><input type="radio"><span>1 jugador</span></label><label><input type="radio"><span>2 jugadores</span></label><label><input type="radio" checked><span>3 jugadores</span></label></div></div></div>`;
}

const playerRow = (p, extra = '') => `<div class="row">${av(p, 'm')}<a class="grow" href="#jugador/${esc(p.user_id)}"><b>${esc(p.nombre)}</b><span>${p.usuario ? '@' + esc(p.usuario) + tick(p) + ' · ' : ''}Hándicap ${hcpTxt(p.hcp)}${p.provincia ? ' · ' + esc(p.provincia) : ''}${p.campos && p.campos[0] ? ' · ' + esc(p.campos[0]) : ''}</span></a>${extra}</div>`;
let JTAB = 'buscar', JF = { prov: '', nombre: '', h: '' };
async function vJugadores(sub) {
  if (RED) return vPersonas(sub);
  setTab('jugadores'); if (sub) JTAB = sub;
  let am = { amigos: [], recibidas: [], enviadas: [] };
  try { if (ME || DEMO) am = await amistades(); } catch (e) { /* sigue */ }
  view.innerHTML = `<div class="sec" style="margin-top:18px"><h2>Jugadores</h2></div>
  <div class="sseg" role="tablist"><button role="tab" data-j="buscar" aria-selected="${JTAB === 'buscar'}">Buscar</button><button role="tab" data-j="amigos" aria-selected="${JTAB === 'amigos'}">Amigos ${am.amigos.length ? '· ' + am.amigos.length : ''}</button><button role="tab" data-j="sol" aria-selected="${JTAB === 'sol'}">Solicitudes${am.recibidas.length ? '<span class="dot">' + am.recibidas.length + '</span>' : ''}</button></div><div id="jl"></div>`;
  view.querySelectorAll('[data-j]').forEach(b => b.onclick = () => { JTAB = b.dataset.j; vJugadores(); });
  const box = $('#jl');
  if (JTAB === 'amigos') {
    box.innerHTML = am.amigos.length ? `<div class="panel glass">${am.amigos.map(p => playerRow(p)).join('')}</div>` : `<div class="empty glass panel"><b>Aún no tienes amigos aquí.</b>Busca a la gente con la que juegas y añádela.<br><button class="btn primary" data-j2="buscar">Buscar jugadores</button></div>`;
  } else if (JTAB === 'sol') {
    box.innerHTML = (am.recibidas.length ? `<div class="panel glass">${am.recibidas.map(p => playerRow(p, `<div style="display:flex;gap:6px"><button class="btn soft sm" data-fno="${esc(p.user_id)}">No</button><button class="btn primary sm" data-fok="${esc(p.user_id)}">Aceptar</button></div>`)).join('')}</div>` : `<div class="empty glass panel"><b>No tienes solicitudes.</b>Cuando alguien quiera ser tu amigo, aparecerá aquí.</div>`)
      + (am.enviadas.length ? `<div class="sec"><h2>Enviadas</h2></div><div class="panel glass">${am.enviadas.map(p => playerRow(p, '<span class="tag mute">Pendiente</span>')).join('')}</div>` : '');
  } else {
    box.innerHTML = `<div class="filters"><select class="pill" id="jp" aria-label="Provincia"><option value="">Toda España</option>${PROVS.map(p => `<option${JF.prov === p ? ' selected' : ''}>${esc(p)}</option>`).join('')}</select>
      ${[['', 'Cualquier hándicap'], ['0-12', 'Hasta 12'], ['12-24', '12 – 24'], ['24-54', 'Más de 24']].map(([k, v]) => `<button class="pill" data-h="${k}" aria-pressed="${JF.h === k}">${v}</button>`).join('')}</div>
      <input class="in" id="jn" type="search" placeholder="Buscar por nombre" value="${esc(JF.nombre)}" style="margin:4px 0 10px;border-radius:999px"><div id="jr">${skel(3)}</div>`;
    box.querySelector('#jp').onchange = e => { JF.prov = e.target.value; load(); };
    box.querySelectorAll('[data-h]').forEach(b => b.onclick = () => { JF.h = b.dataset.h; box.querySelectorAll('[data-h]').forEach(x => x.setAttribute('aria-pressed', x === b)); load(); });
    let tq = 0; box.querySelector('#jn').oninput = e => { clearTimeout(tq); tq = setTimeout(() => { JF.nombre = e.target.value.trim(); load(); }, 250); };
    async function load() {
      let L = []; try { L = await jugadores(JF); } catch (e) { $('#jr').innerHTML = `<div class="empty"><b>No se ha podido cargar.</b>${esc(errMsg(e))}</div>`; return; }
      if (DEMO) L = L.filter(p => (!JF.prov || p.provincia === JF.prov) && (!JF.nombre || p.nombre.toLowerCase().includes(JF.nombre.toLowerCase())));
      if (JF.h) { const [lo, hi] = JF.h.split('-').map(Number); L = L.filter(p => p.hcp != null && p.hcp >= lo && p.hcp <= hi); }
      $('#jr').innerHTML = L.length ? `<div class="panel glass">${L.map(p => playerRow(p)).join('')}</div>` : `<div class="empty glass panel"><b>Nadie con estos filtros todavía.</b>Invita a tus compañeros de partida a Banderín Social.<br><button class="btn primary" data-inv>Invitar</button></div>`;
      const inv = $('#jr [data-inv]'); if (inv) inv.onclick = () => share('Únete a Banderín Social y juguemos juntos', location.origin + '/social/');
    }
    load();
  }
  box.querySelectorAll('[data-j2]').forEach(b => b.onclick = () => { JTAB = b.dataset.j2; vJugadores(); });
  box.querySelectorAll('[data-fok],[data-fno]').forEach(b => b.onclick = async () => {
    if (needReal()) return; const id = b.dataset.fok || b.dataset.fno;
    try { if (b.dataset.fok) await q(SB.from('social_amistades').update({ estado: 'aceptada' }).eq('de', id).eq('para', ME.id)); else await q(SB.from('social_amistades').delete().eq('de', id).eq('para', ME.id));
      toast(b.dataset.fok ? '¡Ahora sois amigos!' : 'Solicitud rechazada'); vJugadores(); badges(); } catch (e) { toast(errMsg(e)); } });
}

function profileBlock(p, c, opts = {}) {
  const contact = c && (c.whatsapp || c.email) ? `<div class="contact" style="justify-content:center;margin-top:12px">${c.whatsapp ? `<a class="btn primary sm" href="https://wa.me/${esc(waNum(c.whatsapp))}" target="_blank" rel="noopener">${I.wa}WhatsApp</a>` : ''}${c.email ? `<a class="btn soft sm" href="mailto:${esc(c.email)}">${I.mail}Correo</a>` : ''}</div>` :
    opts.self ? '' : `<p class="lock" style="justify-content:center;margin-top:12px">${I.lock}<span>Su contacto se ve cuando ${RED ? 'os seguís mutuamente' : 'sois amigos'} o jugáis una partida juntos.</span></p>`;
  return `<div class="panel glass prof">${av(p, 'l')}<h1>${esc(p.nombre)}</h1>${p.usuario ? `<p class="handle">@${esc(p.usuario)}${tick(p)}</p>` : ''}<p class="sub">${p.provincia ? esc(p.provincia) : 'Golfista'}${opts.self && !p.visible ? ' · Oculto en Jugadores' : ''}</p>
    ${opts.red ? `<div class="stats"><div><b>${opts.red.partidas}</b><span>Partidas</span></div><a href="#seguidores/${esc(p.user_id)}"><b>${opts.red.seguidores}</b><span>Seguidores</span></a><a href="#siguiendo/${esc(p.user_id)}"><b>${opts.red.siguiendo}</b><span>Siguiendo</span></a></div>
      <p class="sub" style="margin-top:6px">Hándicap ${hcpTxt(p.hcp)}${opts.red.privado ? ' · ' + I.lock.replace('<svg', '<svg width="13" height="13" style="vertical-align:-2px"') + ' Cuenta privada' : ''}</p>` :
    `<div class="stats"><div><b>${hcpTxt(p.hcp)}</b><span>Hándicap</span></div><div><b>${(p.campos || []).length}</b><span>Campos</span></div><div><b>${opts.n != null ? opts.n : '—'}</b><span>Partidas</span></div></div>`}
    ${p.bio ? `<p class="bio">${esc(p.bio)}</p>` : ''}
    ${(p.campos || []).length ? `<div class="chips" style="justify-content:center">${p.campos.map(x => `<span class="chip" style="padding-right:12px">${esc(x)}</span>`).join('')}</div>` : ''}
    ${contact}${opts.acts ? `<div class="acts">${opts.acts}</div>` : ''}</div>`;
}
async function vJugador(id) {
  if (RED) return vPersona(id);
  setTab('jugadores');
  if (ME && id === ME.id) { location.hash = '#perfil'; return; }
  view.innerHTML = backBtn() + skel(1);
  let r; try { r = await jugador(id); } catch (e) { view.innerHTML = backBtn() + `<div class="empty"><b>No se ha podido cargar.</b>${esc(errMsg(e))}</div>`; return; }
  if (!r) { view.innerHTML = backBtn() + `<div class="empty glass panel"><b>Este perfil no está disponible.</b>Puede que sea privado o que ya no exista.</div>`; return; }
  const btn = r.rel === 'amigos' ? `<button class="btn soft" data-unf>${I.check}Amigos</button>` : r.rel === 'enviada' ? `<button class="btn soft" disabled>Solicitud enviada</button>` :
    r.rel === 'recibida' ? `<button class="btn primary" data-facc>Aceptar amistad</button>` : `<button class="btn primary" data-fadd>${I.plus}Añadir amigo</button>`;
  view.innerHTML = backBtn() + `<div style="margin-top:12px">${profileBlock(r.p, r.c, { n: r.partidas.length, acts: btn })}</div>
    ${r.partidas.length ? `<div class="sec"><h2>Sus próximas partidas</h2></div><div class="list">${r.partidas.map(p => matchCard({ ...p, autorP: r.p, ocupadas: p.ok || 0 })).join('')}</div>` : ''}
    <div class="more smore"><button data-report>Denunciar</button><button data-block>Bloquear</button></div>`;
  const on1 = (s, fn) => { const b = view.querySelector(s); if (b) b.onclick = fn; };
  on1('[data-fadd]', async () => { if (needReal()) return; if (!MYP) return askProfile(); try { await q(SB.from('social_amistades').insert({ de: ME.id, para: id })); toast('Solicitud enviada'); vJugador(id); } catch (e) { toast(errMsg(e)); } });
  on1('[data-facc]', async () => { try { await q(SB.from('social_amistades').update({ estado: 'aceptada' }).eq('de', id).eq('para', ME.id)); toast('¡Ahora sois amigos!'); vJugador(id); badges(); } catch (e) { toast(errMsg(e)); } });
  on1('[data-unf]', () => confirmSheet('¿Quitar de amigos?', 'Dejaréis de ver el contacto del otro (salvo que juguéis una partida juntos).', 'Quitar', async () => {
    try { await q(SB.from('social_amistades').delete().or(`and(de.eq.${ME.id},para.eq.${id}),and(de.eq.${id},para.eq.${ME.id})`)); vJugador(id); } catch (e) { toast(errMsg(e)); } }));
  on1('[data-report]', () => report(id, null));
  on1('[data-block]', () => block(id, r.p.nombre));
}

let MTAB = 'pub';
async function vMias() {
  setTab('mias');
  if (DEMO) { view.innerHTML = `<div class="empty glass panel" style="margin-top:18px"><b>Aquí verás tus partidas.</b>Las que publicas y a las que te apuntas, con sus solicitudes.<br><button class="btn primary" data-login>Entrar</button></div>`; return; }
  view.innerHTML = `<div class="sec" style="margin-top:18px"><h2>Mis partidas</h2></div><div class="sseg" role="tablist"><button role="tab" data-m="pub" aria-selected="${MTAB === 'pub'}">Publicadas</button><button role="tab" data-m="ap" aria-selected="${MTAB === 'ap'}">Me apunté</button></div><div id="mm">${skel(2)}</div><div id="bjList"></div>`;
  if (window.BJ) window.BJ.lista($('#bjList'), bjCtx());
  view.querySelectorAll('[data-m]').forEach(b => b.onclick = () => { MTAB = b.dataset.m; vMias(); });
  try {
    if (MTAB === 'pub') {
      const rows = await q(SB.from('social_partidas').select(MCOLS).eq('autor', ME.id).gte('fecha', addDays(-30)).order('fecha', { ascending: false }));
      const sol = rows.length ? await q(SB.from('social_solicitudes').select('partida,estado').in('partida', rows.map(r => r.id))) : [];
      const L = rows.map(r => ({ ...r, autorP: MYP, mia: true, ocupadas: sol.filter(s => s.partida === r.id && s.estado === 'aceptada').length, pendientes: sol.filter(s => s.partida === r.id && s.estado === 'pendiente').length }));
      $('#mm').innerHTML = L.length ? '<div class="list">' + L.map(matchCard).join('') + '</div>' : `<div class="empty glass panel"><b>No has publicado ninguna partida.</b>¿Juegas este finde? Publícalo y que se apunte alguien.<br><a class="btn primary" href="#publicar">${I.plus}Publicar</a></div>`;
    } else {
      const sol = await q(SB.from('social_solicitudes').select('partida,estado').eq('jugador', ME.id));
      const rows = sol.length ? await q(SB.from('social_partidas').select(MCOLS).in('id', sol.map(s => s.partida)).gte('fecha', addDays(-30)).order('fecha')) : [];
      const prof = await perfilesDe(rows.map(r => r.autor));
      const L = rows.map(r => ({ ...r, autorP: prof.get(r.autor) || { nombre: '' }, yo: sol.find(s => s.partida === r.id), ocupadas: 0 }));
      $('#mm').innerHTML = L.length ? '<div class="list">' + L.map(matchCard).join('') + '</div>' : `<div class="empty glass panel"><b>Aún no te has apuntado a ninguna.</b><br><a class="btn primary" href="#partidas">Ver partidas</a></div>`;
    }
  } catch (e) { $('#mm').innerHTML = `<div class="empty"><b>No se ha podido cargar.</b>${esc(errMsg(e))}</div>`; }
}

async function vPerfil(sub) {
  setTab('perfil');
  if (!ME) {
    view.innerHTML = `<section class="shero"><p class="eb">Tu perfil de jugador</p><h1>Que sepan con quién juegan.</h1><p>Tu nombre, tu hándicap, tus campos y tu zona. Tu contacto, solo si tú quieres.</p><div class="acts"><button class="btn gold" data-login>Entrar con mi cuenta</button></div></section>
    <div style="margin-top:12px">${profileBlock(DEMOD.U[0], null, { n: 1, self: true })}</div><p class="lede" style="text-align:center;margin-top:10px">Perfil de ejemplo</p>`;
    return;
  }
  if (NOSQL) { view.innerHTML = `<div class="empty glass panel" style="margin-top:18px"><b>Falta preparar la base de datos.</b>Cuando esté lista podrás crear tu perfil de jugador.<br><button class="btn ghost" id="lo">Cerrar sesión</button></div>`; $('#lo').onclick = () => SB.auth.signOut(); return; }
  if (sub === 'editar' || !MYP) return await vEditar();
  let n = 0; try { n = (await q(SB.from('social_partidas').select('id').eq('autor', ME.id).gte('fecha', TODAY))).length; } catch (e) { }
  if (RED) { const x = await cifras(ME.id); if (x) MYX = x; }
  view.innerHTML = `<div style="margin-top:14px">${profileBlock(MYP, MYC, { self: true, n, red: RED ? MYX : null, acts: `<a class="btn primary" href="#perfil/editar">Editar perfil</a><button class="btn ghost" data-sh>${I.share}Compartir</button>` })}</div>
    <div class="panel glass" style="margin-top:10px"><div class="lock">${I.lock}<span>${MYC && MYC.publico ? 'Tu contacto es visible para cualquier jugador con cuenta.' : 'Tu contacto solo lo ven tus amigos y quien juega una partida contigo.'} Tu fecha de nacimiento no la ve nadie.</span></div></div>
    <div id="mpart"></div><div id="stats"></div>
    <div class="more smore"><button id="lo">Cerrar sesión</button><button id="unb">Desbloquear jugadores</button><button id="delp">Borrar mi perfil social</button></div>`;
  seccionPartidas(view.querySelector('#mpart'), ME.id);
  seccionEstadisticas(view.querySelector('#stats'), ME.id, true);
  view.querySelector('[data-sh]').onclick = () => share('Juega conmigo en Banderín Social', location.origin + '/social/#jugador/' + ME.id);
  $('#lo').onclick = () => SB.auth.signOut();
  $('#unb').onclick = async () => {
    const b = await q(SB.from('social_bloqueos').select('a_quien')).catch(() => []);
    openSheet(`<h2 id="sheetT">Jugadores bloqueados</h2>${b.length ? b.map(x => `<div class="row"><div class="grow"><b>Jugador bloqueado</b><span>No ves su perfil mientras esté bloqueado</span></div><button class="btn soft sm" data-ub="${esc(x.a_quien)}">Desbloquear</button></div>`).join('') : '<p class="sub">No has bloqueado a nadie.</p>'}`,
      s => s.querySelectorAll('[data-ub]').forEach(x => x.onclick = async () => { await q(SB.from('social_bloqueos').delete().eq('quien', ME.id).eq('a_quien', x.dataset.ub)).catch(() => {}); x.closest('.row').remove(); toast('Desbloqueado'); }));
  };
  $('#delp').onclick = () => confirmSheet('¿Borrar tu perfil social?', 'Se borran tu perfil, tu contacto y tus partidas de Social. Tu cuenta de Banderín y tus avisos siguen igual.', 'Borrar', async () => {
    try { await q(SB.from('social_partidas').delete().eq('autor', ME.id)); await q(SB.from('social_contacto').delete().eq('user_id', ME.id)); await q(SB.from('social_perfiles').delete().eq('user_id', ME.id)); await borrarFotos(null); await refresh(); toast('Perfil borrado'); location.hash = '#partidas'; } catch (e) { toast(errMsg(e)); } });
}

async function vEditar() {
  // Un solo perfil: lo de Social y lo de «Mi cuenta» (hándicap, sexo, federación, socio de…) se editan aquí juntos.
  let datos = null, pre = null, nacAno = null;
  try { const r = (await q(SB.from('perfiles').select('datos').eq('user_id', ME.id).limit(1)))[0]; datos = (r && r.datos) || null; pre = datos && datos.perfil; } catch (e) { }
  try { const r = (await q(SB.from('social_privado').select('nacimiento').eq('user_id', ME.id).limit(1)))[0]; if (r) nacAno = +r.nacimiento.slice(0, 4); } catch (e) { }
  const priv = { sexo: (pre && pre.sexo) || '', fed: (pre && pre.fed) || '', socio: pre && Array.isArray(pre.clubs) ? pre.clubs.filter(c => typeof c === 'string').slice(0, 10) : [] };
  // Clubes escritos a mano en la cuenta («real club puerta de hierro») → el nombre del directorio («Real Club de la Puerta de Hierro»).
  const VACIAS = new Set(['de', 'del', 'la', 'las', 'el', 'los', 'y', 'club', 'golf', 'real', 'cg', 'rcg']);
  const pal = x => fold(x).split(/[^a-z0-9]+/).filter(w => w && !VACIAS.has(w));
  const canon = c => { if (CLUBS.has(c)) return c; const w = pal(c); if (!w.length) return c;
    const hit = [...CLUBS.keys()].filter(k => { const kw = pal(k); return w.every(x => kw.includes(x)); }).sort((a, b) => pal(a).length - pal(b).length);
    return hit[0] || c; };
  const preClubs = pre && Array.isArray(pre.clubs) ? [...new Set(pre.clubs.filter(c => typeof c === 'string').map(canon))].slice(0, 8) : [];
  const base = MYP ? { ...MYP, hcp: MYP.hcp ?? (pre && typeof pre.hcp === 'number' ? pre.hcp : null) } : null;
  const p = base || { nombre: (ME.user_metadata && (ME.user_metadata.full_name || ME.user_metadata.name)) || '', hcp: pre && typeof pre.hcp === 'number' ? pre.hcp : null, provincia: (preClubs.map(c => CLUBS.get(c)).find(Boolean)) || '', campos: preClubs, bio: '', visible: true };
  const c = MYC || { whatsapp: '', email: ME.email || '', publico: false };
  let campos = [...(p.campos || [])], socio = [...priv.socio];
  const nuevo = !MYP;
  view.innerHTML = `${MYP ? backBtn() : ''}<div class="sec" style="margin-top:18px"><h2>${nuevo ? (pre ? 'Activa tu perfil en Social' : 'Crea tu perfil de jugador') : 'Editar mi perfil'}</h2></div>
  ${nuevo ? `<p class="lede">${pre ? 'Tu perfil de Banderín ya está aquí. Para que te vean otros jugadores solo faltan el nombre que verán y tu fecha de nacimiento.' : 'Un solo perfil para Torneos y para Social. Dos minutos.'}</p>` : ''}
  <form id="ef" class="panel glass" novalidate>
    <div class="fotopick"><span id="fprev">${av({ ...p, user_id: ME.id }, 'l')}</span>
      <div><b>Foto de perfil</b><small>Opcional. Que se te vea la cara ayuda a quedar. La ven solo los jugadores con cuenta.</small>
      <div class="fbtns"><label class="btn soft sm">Elegir foto<input type="file" accept="image/*" id="ffile" hidden></label>
      ${matchMedia('(pointer:coarse)').matches ? '<label class="btn soft sm">Hacer foto<input type="file" accept="image/*" capture="user" id="fcam" hidden></label>' : ''}
      <button type="button" class="btn ghost sm" id="fdel"${p.foto ? '' : ' hidden'}>Quitar</button></div></div></div>
    <label class="field"><span>Nombre que verán los demás</span><input class="in" name="nombre" maxlength="40" required value="${esc(p.nombre)}" placeholder="Ej.: Lucía M."><small>Puedes poner solo tu nombre y la inicial del apellido.</small></label>
    <label class="field"><span>Nombre de usuario</span><div class="arroba"><b>@</b><input class="in" name="usuario" maxlength="20" autocapitalize="none" autocomplete="off" spellcheck="false" value="${esc(p.usuario || '')}" placeholder="lucia.m"></div><small id="uok">Único: nadie más puede tenerlo. Minúsculas, números, punto y guion bajo.</small></label>
    ${EST && !EST.edad ? `<label class="field"><span>Fecha de nacimiento</span><input class="in" type="date" name="nac" required max="${addDays(-365 * 16 - 4)}"><small>No la ve nadie. Hay que tener al menos 16 años. No se puede cambiar después.</small></label>` : ''}
    ${nuevo && pre ? '<details class="rest"><summary>Revisar el resto de tu perfil <small>(ya relleno con tu cuenta)</small></summary>' : '<div>'}
    <div class="two"><label class="field"><span>Hándicap</span><input class="in" type="number" name="hcp" step="0.1" min="-10" max="54" inputmode="decimal" value="${p.hcp ?? ''}" placeholder="18,4"></label>
      <label class="field"><span>Provincia</span><select class="in" name="prov"><option value="">Elige</option>${PROVS.map(x => `<option${p.provincia === x ? ' selected' : ''}>${esc(x)}</option>`).join('')}</select></label></div>
    <div class="field"><span>Campos donde te gusta jugar <small style="display:inline;color:var(--muted)">(hasta 8)</small></span><input class="in" id="cq" placeholder="Busca un club" autocomplete="off"><div class="sugg glass" id="cs" hidden></div><div class="chips" id="cc"></div></div>
    <label class="field"><span>Sobre ti <small style="display:inline;color:var(--muted)">(opcional)</small></span><textarea class="in" name="bio" maxlength="280" placeholder="Cuándo sueles jugar, qué formatos te gustan…">${esc(p.bio || '')}</textarea></label>
    <div class="sec" style="margin:8px 0 6px"><h2 style="font-size:20px">Para los torneos</h2></div>
    <p class="lede" style="margin:0 0 10px">Privado: no lo ve nadie. Sirve para que Torneos te marque los que encajan contigo.</p>
    <div class="two"><label class="field"><span>Sexo de competición</span><select class="in" name="sexo"><option value="">Sin indicar</option><option value="M"${priv.sexo === 'M' ? ' selected' : ''}>Masculino</option><option value="F"${priv.sexo === 'F' ? ' selected' : ''}>Femenino</option></select></label>
      <label class="field"><span>Federación autonómica</span><select class="in" name="fed"><option value="">Sin indicar</option>${CCAA.map(x => `<option${priv.fed === x ? ' selected' : ''}>${esc(x)}</option>`).join('')}</select></label></div>
    <div class="field"><span>Clubes de los que eres socio <small style="display:inline;color:var(--muted)">(para los torneos solo para socios)</small></span><input class="in" id="sq" placeholder="Busca tu club" autocomplete="off"><div class="sugg glass" id="ss" hidden></div><div class="chips" id="sc"></div></div>
    <div class="sec" style="margin:8px 0 6px"><h2 style="font-size:20px">Contacto</h2></div>
    <p class="lede" style="margin:0 0 10px">Solo lo ven tus amigos y los jugadores con los que quedas, salvo que lo hagas público.</p>
    <div class="two"><label class="field"><span>WhatsApp</span><input class="in" type="tel" name="wa" inputmode="tel" maxlength="17" value="${esc(c.whatsapp || '')}" placeholder="600 123 456"></label>
      <label class="field"><span>Correo</span><input class="in" type="email" name="em" maxlength="120" value="${esc(c.email || '')}"></label></div>
    <div class="switch"><div><b>Contacto visible para todos</b><small>${EST && EST.mayor ? 'Cualquier jugador con cuenta lo verá.' : 'Solo para mayores de 18. Así protegemos a los más jóvenes.'}</small></div><input type="checkbox" name="pub" aria-label="Contacto visible para todos"${c.publico ? ' checked' : ''}${EST && EST.mayor ? '' : ' disabled'}></div>
    <div class="switch"><div><b>Aparecer en «Jugadores»</b><small>Si lo apagas, solo te verán tus amigos y con quien juegues.</small></div><input type="checkbox" name="vis" aria-label="Aparecer en Jugadores"${p.visible !== false ? ' checked' : ''}></div>
    ${RED ? `<div class="switch"><div><b>Cuenta privada</b><small>Tendrás que aceptar a cada seguidor, y solo ellos verán tus partidas y tus listas.</small></div><input type="checkbox" name="priv" aria-label="Cuenta privada"${PRIV ? ' checked' : ''}></div>` : ''}
    <div class="switch"><div><b>Avisarme por correo</b><small>Cuando alguien pida unirse a tu partida, te acepten o te pidan amistad. Como mucho 12 al día.</small></div><input type="checkbox" name="av" aria-label="Avisarme por correo"${!EST || EST.avisos !== false ? ' checked' : ''}></div>
    ${nuevo && pre ? '</details>' : '</div>'}
    ${nuevo ? `<label class="okrow"><input type="checkbox" name="ok"><span>Tengo 16 años o más y acepto las <a href="/#terminos" target="_blank" rel="noopener">normas de Banderín Social</a> y la <a href="/#privacidad" target="_blank" rel="noopener">política de privacidad</a>. Los demás jugadores verán mi nombre, hándicap, provincia y campos.</span></label>` : ''}
    <p class="err" id="eerr" hidden></p>
    <button class="btn primary block" type="submit" style="margin-top:14px">${nuevo ? (pre ? 'Activar mi perfil' : 'Crear mi perfil') : 'Guardar'}</button>
  </form>`;
  const f = view.querySelector('#ef'), cq = f.querySelector('#cq'), cs = f.querySelector('#cs'), cc = f.querySelector('#cc');
  const drawC = () => { cc.innerHTML = campos.map((x, i) => `<span class="chip">${esc(x)}<button type="button" data-rm="${i}" aria-label="Quitar ${esc(x)}">×</button></span>`).join(''); cq.disabled = campos.length >= 8; };
  drawC();
  // Usuario: se limpia al escribir y se comprueba si está libre.
  let uLibre = null, tu = 0; const uok = f.querySelector('#uok'), uokTxt = uok.textContent;
  f.usuario.oninput = () => { const v = f.usuario.value.toLowerCase().replace(/[^a-z0-9._]/g, '').slice(0, 20); if (v !== f.usuario.value) f.usuario.value = v;
    clearTimeout(tu); uLibre = null; uok.textContent = uokTxt; uok.className = '';
    if (v.length < 3) return;
    tu = setTimeout(async () => { const { data, error } = await SB.rpc('social_usuario_libre', { u: v }); if (error || f.usuario.value !== v) return;
      uLibre = !!data; uok.textContent = data ? '@' + v + ' está libre.' : '@' + v + ' no está disponible. Prueba con otro.'; uok.className = data ? 'ok' : 'bad'; }, 350); };
  // Foto: 'keep' sin cambios, Blob nueva, null para quitarla.
  let foto = 'keep';
  const fprev = f.querySelector('#fprev'), fdel = f.querySelector('#fdel');
  const pintaFoto = url => { fprev.innerHTML = av({ ...p, user_id: ME.id, foto: null, _fotoLocal: url }, 'l'); };
  const elegir = async inp => { const file = inp.files && inp.files[0]; inp.value = ''; if (!file) return;
    try { foto = await prepararFoto(file); pintaFoto(URL.createObjectURL(foto)); fdel.hidden = false; }
    catch (e) { toast('No se ha podido leer esa foto. Prueba con otra (JPG o PNG).'); } };
  f.querySelector('#ffile').onchange = e => elegir(e.target);
  const fcam = f.querySelector('#fcam'); if (fcam) fcam.onchange = e => elegir(e.target);
  fdel.onclick = () => { foto = null; pintaFoto(null); fdel.hidden = true; };
  const sq = f.querySelector('#sq'), ss = f.querySelector('#ss'), sc = f.querySelector('#sc');
  const drawS = () => { sc.innerHTML = socio.map((x, i) => `<span class="chip">${esc(x)}<button type="button" data-rm="${i}" aria-label="Quitar ${esc(x)}">×</button></span>`).join(''); sq.disabled = socio.length >= 10; };
  drawS();
  sc.onclick = e => { const b = e.target.closest('[data-rm]'); if (b) { socio.splice(+b.dataset.rm, 1); drawS(); } };
  sq.oninput = () => { const L = findTClubs(sq.value, socio); ss.hidden = !L.length; ss.innerHTML = clubSugg(L); };
  ss.onclick = e => { const b = e.target.closest('[data-c]'); if (!b) return; socio.push(b.dataset.c); sq.value = ''; ss.hidden = true; drawS(); };
  cc.onclick = e => { const b = e.target.closest('[data-rm]'); if (b) { campos.splice(+b.dataset.rm, 1); drawC(); } };
  cq.oninput = () => { const L = findClubs(cq.value, campos); cs.hidden = !L.length; cs.innerHTML = clubSugg(L); };
  cs.onclick = e => { const b = e.target.closest('[data-c]'); if (!b) return; campos.push(b.dataset.c); cq.value = ''; cs.hidden = true; drawC(); if (!f.prov.value) f.prov.value = CLUBS.get(b.dataset.c) || ''; };
  f.onsubmit = async e => {
    e.preventDefault(); const er = f.querySelector('#eerr'); er.hidden = true;
    const nombre = f.nombre.value.trim(), hcp = f.hcp.value === '' ? null : Math.round(+f.hcp.value * 10) / 10;
    const wa = f.wa.value.trim(), em = f.em.value.trim();
    const usu = f.usuario.value.trim().toLowerCase();
    if (usu && usu.length < 3) { er.hidden = false; er.textContent = 'El usuario tiene que tener al menos 3 caracteres.'; return; }
    if (uLibre === false) { er.hidden = false; er.textContent = 'Ese nombre de usuario ya lo tiene otra persona. Prueba con otro.'; return; }
    const bad = f.ok && !f.ok.checked ? 'Para crear tu perfil tienes que aceptar las normas y la política de privacidad.' : nombre.length < 2 ? 'Escribe tu nombre.' : f.nac && !f.nac.value ? 'Pon tu fecha de nacimiento.' : f.nac && f.nac.value > addDays(-365 * 16 - 4) ? 'Hay que tener al menos 16 años.' :
      hcp != null && (hcp < -10 || hcp > 54) ? 'El hándicap va de -10 a 54.' : wa && !/^\+?[0-9 ]{9,17}$/.test(wa) ? 'El WhatsApp no parece válido.' : em && !/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(em) ? 'El correo no parece válido.' : '';
    if (bad) { er.hidden = false; er.textContent = bad; const d = f.querySelector('details.rest'); if (d && /hándicap|WhatsApp|correo no/i.test(bad)) d.open = true; return; }
    const btn = f.querySelector('[type=submit]'); btn.disabled = true;
    try {
      if (f.nac && EST && !EST.edad) { await q(SB.from('social_privado').insert({ user_id: ME.id, nacimiento: f.nac.value })); EST.edad = true; EST.mayor = f.nac.value <= addDays(-365 * 18 - 5); }
      let fotoPath = MYP ? MYP.foto || null : null;
      if (foto instanceof Blob) {
        const ext = foto.type === 'image/webp' ? 'webp' : 'jpg', path = ME.id + '/' + Date.now() + '.' + ext;
        const up = await SB.storage.from('avatares').upload(path, foto, { contentType: foto.type, upsert: false, cacheControl: '86400' });
        if (up.error) throw new Error('No se ha podido subir la foto. Inténtalo de nuevo.');
        fotoPath = path;
      } else if (foto === null) fotoPath = null;
      await q(SB.from('social_perfiles').upsert({ user_id: ME.id, nombre, hcp, provincia: f.prov.value || null, campos, bio: f.bio.value.trim() || null, visible: f.vis.checked, avisos: f.av.checked, foto: fotoPath, ...(usu ? { usuario: usu } : {}), ...(RED && f.priv ? { privado: f.priv.checked } : {}) }));
      if (foto !== 'keep') borrarFotos(fotoPath);
      if (wa || em) await q(SB.from('social_contacto').upsert({ user_id: ME.id, whatsapp: wa || null, email: em || null, publico: !!f.pub.checked }));
      else await q(SB.from('social_contacto').delete().eq('user_id', ME.id));
      // Mismo perfil en «Mi cuenta»: se guarda en la cuenta y Torneos lo usa al volver a la portada.
      const ano = f.nac && f.nac.value ? +f.nac.value.slice(0, 4) : nacAno || (pre && pre.nac) || null;
      const perfil = { ...(pre || {}), v: 1, hcp, nac: ano, sexo: f.sexo.value || null, fed: f.fed.value || null, clubs: socio.slice(), ts: Date.now() };
      const nd = { v: 1, sigo: { v: 1, clubs: [], prov: [] }, saved: [], played: [], ...(datos || {}), perfil, ts: Date.now() };
      await q(SB.from('perfiles').upsert({ user_id: ME.id, datos: nd, actualizado: new Date().toISOString() }));
      try { localStorage.setItem('banderin.perfil', JSON.stringify(perfil)); } catch (e3) { }
      await refresh(); toast(nuevo ? (pre ? '¡Ya estás en Social!' : '¡Perfil creado!') : 'Guardado'); location.hash = nuevo ? '#partidas' : '#perfil';
    } catch (e2) { er.hidden = false; er.textContent = errMsg(e2); btn.disabled = false; }
  };
}

// ───────── Red: seguir, feed, me gusta y comentarios (db/migracion-2026-12-01-red.sql) ─────────
const hace = iso => { const d = new Date(iso), s = (Date.now() - d) / 1000; if (isNaN(d)) return ''; if (s < 60) return 'ahora';
  const rt = F.rt || (F.rt = new Intl.RelativeTimeFormat('es-ES', { numeric: 'auto', style: 'short' }));
  for (const [u, n] of [['day', 86400], ['hour', 3600], ['minute', 60]]) if (s >= n) return rt.format(-Math.floor(s / n), u);
  return ''; };
async function cifras(id) { const { data, error } = await SB.rpc('social_cifras', { u: id }); if (error) throw error; return data; }
async function seguirA(id) { if (!MYP) { askProfile(); return null; }
  const r = await q(SB.from('social_seguir').insert({ seguido: id }).select('estado')); return (r[0] || {}).estado || 'aceptado'; }
async function dejarA(id) { await q(SB.from('social_seguir').delete().eq('seguidor', ME.id).eq('seguido', id)); }
const btnSeguir = (id, st, meSigue, sm) => `<button class="btn ${st ? 'soft' : 'primary'}${sm ? ' sm' : ''}" data-seg="${esc(id)}" data-st="${st || ''}">${st === 'aceptado' ? 'Siguiendo' : st === 'pendiente' ? 'Solicitado' : meSigue ? 'Seguir también' : 'Seguir'}</button>`;
// Botones Seguir de cualquier vista (delegado): seguir al momento; dejar de seguir con confirmación.
document.addEventListener('click', e => {
  const b = e.target.closest('[data-seg]'); if (!b) return; e.preventDefault(); if (needReal()) return;
  const id = b.dataset.seg, st = b.dataset.st;
  const pinta = x => { b.dataset.st = x || ''; b.className = 'btn ' + (x ? 'soft' : 'primary') + (b.classList.contains('sm') ? ' sm' : ''); b.textContent = x === 'aceptado' ? 'Siguiendo' : x === 'pendiente' ? 'Solicitado' : 'Seguir'; };
  if (!st) { b.disabled = true; seguirA(id).then(x => { if (x) { pinta(x); toast(x === 'pendiente' ? 'Solicitud enviada' : 'Siguiendo'); } }).catch(er => toast(errMsg(er))).finally(() => b.disabled = false); return; }
  confirmSheet(st === 'pendiente' ? '¿Retirar la solicitud?' : '¿Dejar de seguir?', st === 'pendiente' ? 'Podrás volver a pedirlo cuando quieras.' : 'Dejarás de ver sus partidas en tu feed.', st === 'pendiente' ? 'Retirar' : 'Dejar de seguir',
    async () => { try { await dejarA(id); pinta(''); } catch (er) { toast(errMsg(er)); } });
});

// Tres puntos de tus publicaciones: en el feed o solo en tu perfil, editar el texto y eliminar.
document.addEventListener('click', e => {
  const b = e.target.closest('[data-pm]'); if (!b) return; e.preventDefault();
  const id = b.dataset.pm, oc = b.dataset.oc === '1', art = b.closest('article'), pie = art && art.querySelector('.pie');
  const recargar = () => route();
  openSheet(`<h2 id="sheetT">Tu publicación</h2>
    <p class="sub" style="margin-bottom:6px">Quién la ve</p>
    <button class="btn ${oc ? 'soft' : 'primary'} block" data-o="feed">${oc ? '' : '✓ '}En el feed</button>
    <button class="btn ${oc ? 'primary' : 'soft'} block" data-o="yo" style="margin-top:8px">${oc ? '✓ ' : ''}Solo mi perfil</button>
    <a class="btn ghost block" href="#juego/${esc(id)}/editar" style="margin-top:14px" data-close>Editar la vuelta</a>
    <button class="btn ghost block" data-o="pie" style="margin-top:8px">${pie ? 'Editar el texto' : 'Añadir un texto'}</button>
    <button class="btn ghost block" data-o="del" style="margin-top:8px;color:var(--crit)">Eliminar vuelta</button>`, s => {
    s.querySelectorAll('[data-o]').forEach(x => x.onclick = async () => {
      const o = x.dataset.o;
      if (o === 'feed' || o === 'yo') { try { await q(SB.from('social_partidas').update({ oculta: o === 'yo' }).eq('id', id)); closeSheet(); toast(o === 'yo' ? 'Ahora solo sale en tu perfil' : 'Publicada en el feed'); recargar(); } catch (er) { toast(errMsg(er)); } }
      else if (o === 'del') { closeSheet(); confirmSheet('¿Eliminar esta vuelta?', 'Se borran la tarjeta, los golpes, los me gusta y los comentarios. No se puede deshacer.', 'Eliminar', async () => { try { await q(SB.from('social_partidas').delete().eq('id', id)); toast('Vuelta eliminada'); recargar(); } catch (er) { toast(errMsg(er)); } }); }
      else if (o === 'pie') {
        openSheet(`<h2 id="sheetT">Texto de la publicación</h2><textarea class="in" id="pt" maxlength="280" rows="4" placeholder="Cuenta algo de la vuelta…">${esc(pie ? pie.textContent : '')}</textarea>
          <button class="btn primary block" id="pg" style="margin-top:10px">Guardar</button>`, s2 => { const t = s2.querySelector('#pt'); t.focus();
          s2.querySelector('#pg').onclick = async () => { const v = t.value.trim().slice(0, 280);
            try { await q(SB.from('social_partidas').update({ nota: v || null }).eq('id', id)); closeSheet(); toast('Guardado'); recargar(); } catch (er) { toast(errMsg(er)); } }; });
      }
    });
  });
});

let FMODO = 'siguiendo';
async function vFeed(arg) {
  setTab('feed'); if (arg === 'parati') FMODO = 'para_ti'; else if (arg === 'siguiendo') FMODO = 'siguiendo';
  const nombre = MYP ? MYP.nombre.split(' ')[0] : '';
  view.innerHTML = `<section class="shero"><p class="eb">Banderín Social</p><h1>${nombre ? 'Hola, ' + esc(nombre) + '.' : 'Tu red de golf.'}</h1>
    <p>Lo que juega la gente que sigues, las partidas que buscan compañeros y quién se ha apuntado a qué.</p>
    <div class="acts"><a class="btn gold" href="#publicar">${I.plus}Buscar gente</a><a class="btn ghost" href="#jugar">⛳ Jugar ahora</a></div></section>
    <div class="sseg" role="tablist"><button role="tab" data-fm="siguiendo" aria-selected="${FMODO === 'siguiendo'}">Siguiendo</button><button role="tab" data-fm="para_ti" aria-selected="${FMODO === 'para_ti'}">Para ti</button></div>
    <div id="fsol"></div><div id="fl">${skel(3)}</div>`;
  view.querySelectorAll('[data-fm]').forEach(b => b.onclick = () => { FMODO = b.dataset.fm; vFeed(); });
  solicitudesSeguir($('#fsol'));
  let items = [], sug = [];
  try {
    const [a, b] = await Promise.all([SB.rpc('social_feed', { modo: FMODO, cuantos: 30 }), SB.rpc('social_sugerencias', { cuantos: 12 })]);
    if (a.error) throw a.error; items = a.data || []; sug = await firmar(b.data || []);
  } catch (e) { $('#fl').innerHTML = `<div class="empty"><b>No se ha podido cargar.</b>${esc(errMsg(e))}</div>`; return; }
  const prof = await perfilesDe(items.map(i => i.autor));
  const sugHtml = sug.length ? `<div class="sec"><h2>Gente que quizá conozcas</h2><a href="#jugadores">Ver más</a></div><div class="rail">${sug.map(u => `<div class="tcard glass pcard">${av(u, 'l')}<a href="#jugador/${esc(u.user_id)}"><h4>${esc(u.nombre)}</h4>${u.usuario ? `<p class="handle">@${esc(u.usuario)}</p>` : ''}</a><p>${esc(u.motivo || u.provincia || '')}</p>${btnSeguir(u.user_id, null, false, true)}</div>`).join('')}</div>` : '';
  let sigo = new Set(); try { (await q(SB.from('social_seguir').select('seguido').eq('seguidor', ME.id))).forEach(r => sigo.add(r.seguido)); } catch (e) { }
  const card = i => itemHtml(i, prof, sigo);
  const L = items.map(card); if (L.length) L.splice(Math.min(3, L.length), 0, sugHtml);
  $('#fl').innerHTML = items.length ? L.join('') : `<div class="empty glass panel"><b>${FMODO === 'siguiendo' ? 'Sigue a gente con la que juegas.' : 'Aún no hay nada por aquí.'}</b>${FMODO === 'siguiendo' ? 'Verás sus partidas, sus resultados y cuándo buscan compañeros.' : 'Publica tu próxima partida y aparecerá aquí.'}<br>${FMODO === 'siguiendo' ? '<button class="btn primary" data-fm2>Ver «Para ti»</button>' : `<a class="btn primary" href="#publicar">${I.plus}Publicar partida</a>`}</div>` + sugHtml;
  const f2 = $('#fl [data-fm2]'); if (f2) f2.onclick = () => { FMODO = 'para_ti'; vFeed(); };
  $('#fl').querySelectorAll('[data-lk]').forEach(b => b.onclick = () => meGusta(b));
  $('#fl').querySelectorAll('[data-cm]').forEach(b => b.onclick = () => comentariosSheet(b.dataset.cm, n => { b.querySelector('span').textContent = n; }));
}
const MODN = { match: 'Match play', nassau: 'Nassau', sindicato: 'Sindicato', stableford: 'Stableford', medal: 'Medal', skins: 'Skins', mejorbola: 'Mejor bola', fbstable: 'Stableford por parejas', mejorpeor: 'Mejor y peor', sumamejor: 'Suma y mejor', vegas: 'Vegas', sixes: 'Sixes' };
async function meGusta(b) {
  if (needReal()) return; const on = b.getAttribute('aria-pressed') !== 'true', n = b.querySelector('span');
  b.setAttribute('aria-pressed', on); b.classList.toggle('on', on); n.textContent = +n.textContent + (on ? 1 : -1);
  try { if (on) await q(SB.from('social_me_gusta').insert({ partida: b.dataset.lk })); else await q(SB.from('social_me_gusta').delete().eq('partida', b.dataset.lk).eq('usuario', ME.id)); }
  catch (e) { b.setAttribute('aria-pressed', !on); b.classList.toggle('on', !on); n.textContent = +n.textContent + (on ? -1 : 1); toast(errMsg(e)); }
}
async function listaComentarios(pid) {
  const cs = await q(SB.from('social_comentarios').select('id,autor,texto,creado').eq('partida', pid).order('id').limit(300));
  return { cs, prof: await perfilesDe(cs.map(c => c.autor)) };
}
const comentarioHtml = (c, prof, puedeBorrar) => { const w = prof.get(c.autor) || { nombre: 'Jugador', user_id: c.autor };
  return `<div class="cm">${av(w, 's')}<div class="grow"><b>${esc(w.nombre)}</b> <time>${esc(hace(c.creado))}</time><p>${esc(c.texto)}</p></div>${puedeBorrar(c) ? `<button class="x" data-cdel="${c.id}" aria-label="Borrar comentario">×</button>` : ''}</div>`; };
function comentariosSheet(pid, alCambiar) {
  openSheet(`<h2 id="sheetT">Comentarios</h2><div id="cms" class="cms"><p class="lede">Cargando…</p></div>
    <form id="cmf" class="cform"><input class="in" id="cmt" maxlength="400" placeholder="Añade un comentario…" autocomplete="off" aria-label="Comentario"><button class="btn primary" type="submit">Publicar</button></form>`, s => pintarComentarios(s, pid, alCambiar));
}
async function pintarComentarios(root, pid, alCambiar, autorPartida) {
  const box = root.querySelector('.cms'), f = root.querySelector('.cform'), inp = f.querySelector('input');
  if (autorPartida === undefined) { try { autorPartida = (await q(SB.from('social_partidas').select('autor').eq('id', pid).limit(1)))[0]?.autor; } catch (e) { } }
  const pinta = async () => { const { cs, prof } = await listaComentarios(pid);
    box.innerHTML = cs.length ? cs.map(c => comentarioHtml(c, prof, x => x.autor === ME.id || autorPartida === ME.id)).join('') : '<p class="lede" style="margin:0">Sé el primero en comentar.</p>';
    if (alCambiar) alCambiar(cs.length);
    box.querySelectorAll('[data-cdel]').forEach(b => b.onclick = async () => { try { await q(SB.from('social_comentarios').delete().eq('id', b.dataset.cdel)); pinta(); } catch (e) { toast(errMsg(e)); } }); };
  try { await pinta(); } catch (e) { box.innerHTML = `<p class="lede">${esc(errMsg(e))}</p>`; }
  f.onsubmit = async e => { e.preventDefault(); if (needReal()) return; if (!MYP) return askProfile(); const t = inp.value.trim(); if (!t) return; inp.value = '';
    try { await q(SB.from('social_comentarios').insert({ partida: pid, texto: t })); pinta(); } catch (er) { inp.value = t; toast(errMsg(er)); } };
}
async function reacciones(el, p) {
  if (!el) return;
  let lk = []; try { lk = await q(SB.from('social_me_gusta').select('usuario').eq('partida', p.id).limit(1000)); } catch (e) { return; }
  const mio = lk.some(x => x.usuario === ME.id);
  el.innerHTML = `<div class="panel glass" style="margin-top:14px"><div class="react" style="padding:0 0 8px"><button class="lk${mio ? ' on' : ''}" data-lk="${esc(p.id)}" aria-pressed="${mio}" aria-label="Me gusta">${I.heart}<span>${lk.length}</span></button><b style="font-size:15px">Comentarios</b></div>
    <div class="cms"><p class="lede" style="margin:0">Cargando…</p></div><form class="cform"><input class="in" maxlength="400" placeholder="Añade un comentario…" autocomplete="off" aria-label="Comentario"><button class="btn primary" type="submit">Publicar</button></form>
    <p class="lede" style="margin:8px 0 0;font-size:12px">Los comentarios los ve quien puede ver la partida. El chat sigue siendo solo de los jugadores.</p></div>`;
  el.querySelector('[data-lk]').onclick = e => meGusta(e.currentTarget);
  pintarComentarios(el, p.id, null, p.autor);
}
async function solicitudesSeguir(el) {
  if (!el) return;
  let r = []; try { r = await q(SB.from('social_seguir').select('seguidor').eq('seguido', ME.id).eq('estado', 'pendiente')); } catch (e) { return; }
  if (!r.length) { el.innerHTML = ''; return; }
  const prof = await perfilesDe(r.map(x => x.seguidor));
  el.innerHTML = `<div class="sec"><h2>Quieren seguirte <span class="dot">${r.length}</span></h2></div><div class="panel glass">${r.map(x => prof.get(x.seguidor)).filter(Boolean).map(u => playerRow(u, `<div style="display:flex;gap:6px"><button class="btn soft sm" data-sno="${esc(u.user_id)}">No</button><button class="btn primary sm" data-sok="${esc(u.user_id)}">Aceptar</button></div>`)).join('')}</div>`;
  el.querySelectorAll('[data-sok],[data-sno]').forEach(b => b.onclick = async () => { const id = b.dataset.sok || b.dataset.sno;
    try { if (b.dataset.sok) await q(SB.from('social_seguir').update({ estado: 'aceptado' }).eq('seguidor', id).eq('seguido', ME.id)); else await q(SB.from('social_seguir').delete().eq('seguidor', id).eq('seguido', ME.id));
      toast(b.dataset.sok ? 'Ahora te sigue' : 'Solicitud rechazada'); solicitudesSeguir(el); badges(); } catch (e) { toast(errMsg(e)); } });
}
async function vPersona(id) {
  setTab('jugadores');
  if (ME && id === ME.id) { location.hash = '#perfil'; return; }
  view.innerHTML = backBtn() + skel(1);
  let p, c, x, ps = [];
  try {
    p = (await firmar(await q(SB.from('social_perfiles').select(PCOLS).eq('user_id', id).limit(1))))[0];
    if (!p) { view.innerHTML = backBtn() + `<div class="empty glass panel"><b>Este perfil no está disponible.</b>Puede que ya no exista.</div>`; return; }
    [c, x] = await Promise.all([q(SB.from('social_contacto').select('user_id,whatsapp,email,publico').eq('user_id', id).limit(1)).then(r => r[0] || null), cifras(id)]);
    if (x && x.ve) ps = await q(SB.from('social_partidas').select(MCOLS).eq('autor', id).order('fecha', { ascending: false }).limit(30));
  } catch (e) { view.innerHTML = backBtn() + `<div class="empty"><b>No se ha podido cargar.</b>${esc(errMsg(e))}</div>`; return; }
  const prox = ps.filter(m => m.fecha >= TODAY).reverse(), pas = ps.filter(m => m.fecha < TODAY);
  const card = m => matchCard({ ...m, autorP: p, ocupadas: 0 });
  view.innerHTML = backBtn() + `<div style="margin-top:12px">${profileBlock(p, c, { red: x, acts: btnSeguir(id, x && x.yo_sigo, x && x.me_sigue) + (x && x.me_sigue ? '<span class="tag" style="align-self:center">Te sigue</span>' : '') })}</div>
    ${x && !x.ve ? `<div class="empty glass panel">${I.lock}<b>Esta cuenta es privada.</b>Síguela para ver sus partidas.</div>` : ''}
    <div id="ppart"></div><div id="stats"></div>
    <div class="more smore">${x && x.me_sigue ? '<button data-qs>Quitar de mis seguidores</button>' : ''}<button data-report>Denunciar</button><button data-block>Bloquear</button></div>`;
  if (x && x.ve) seccionPartidas(view.querySelector('#ppart'), id);
  seccionEstadisticas(view.querySelector('#stats'), id, false);
  const on1 = (s, fn) => { const b = view.querySelector(s); if (b) b.onclick = fn; };
  on1('[data-qs]', () => confirmSheet('¿Quitar de tus seguidores?', 'No se le avisa. Podrá volver a seguirte.', 'Quitar', async () => { try { await q(SB.from('social_seguir').delete().eq('seguidor', id).eq('seguido', ME.id)); vPersona(id); } catch (e) { toast(errMsg(e)); } }));
  on1('[data-report]', () => report(id, null));
  on1('[data-block]', () => block(id, p.nombre));
}
async function vLista(tipo, id) {
  setTab('perfil'); id = id || ME.id;
  view.innerHTML = backBtn() + skel(2);
  const seg = tipo === 'seguidores';
  let rows = [], prof = new Map(), mios = new Map();
  try {
    rows = await q(SB.from('social_seguir').select('seguidor,seguido').eq(seg ? 'seguido' : 'seguidor', id).eq('estado', 'aceptado').order('creado', { ascending: false }).limit(300));
    const ids = rows.map(r => seg ? r.seguidor : r.seguido); prof = await perfilesDe(ids);
    if (ids.length) (await q(SB.from('social_seguir').select('seguido,estado').eq('seguidor', ME.id).in('seguido', ids))).forEach(r => mios.set(r.seguido, r.estado));
  } catch (e) { view.innerHTML = backBtn() + `<div class="empty"><b>No se ha podido cargar.</b>${esc(errMsg(e))}</div>`; return; }
  const L = rows.map(r => prof.get(seg ? r.seguidor : r.seguido)).filter(Boolean);
  view.innerHTML = backBtn() + `<div class="sseg" role="tablist"><a role="tab" class="segl" href="#seguidores/${esc(id)}" aria-selected="${seg}">Seguidores</a><a role="tab" class="segl" href="#siguiendo/${esc(id)}" aria-selected="${!seg}">Siguiendo</a></div>
    ${L.length ? `<div class="panel glass">${L.map(u => playerRow(u, u.user_id === ME.id ? '' : btnSeguir(u.user_id, mios.get(u.user_id), false, true))).join('')}</div>` : `<div class="empty glass panel"><b>${seg ? 'Todavía no hay seguidores.' : 'Todavía no sigue a nadie.'}</b></div>`}`;
}
let PQ = '';
async function vPersonas() {
  setTab('jugadores');
  view.innerHTML = `<div class="sec" style="margin-top:18px"><h2>Personas</h2></div>
    <input class="in" id="pq" type="search" placeholder="Buscar por nombre o @usuario" value="${esc(PQ)}" style="margin:4px 0 10px;border-radius:999px">
    <div id="psol"></div><div id="pr">${skel(3)}</div>`;
  solicitudesSeguir($('#psol'));
  let tq = 0; $('#pq').oninput = e => { clearTimeout(tq); tq = setTimeout(() => { PQ = e.target.value.trim(); load(); }, 250); };
  async function load() {
    const box = $('#pr'); if (!box) return;
    try {
      let L, mot = new Map();
      if (PQ.length >= 2) { const w = PQ.replace(/[@%_,()*]/g, ''); L = await firmar(await q(SB.from('social_perfiles').select(PCOLS).neq('user_id', ME.id).or(`nombre.ilike.*${w}*,usuario.ilike.*${w}*`).order('nombre').limit(40))); }
      else { const { data, error } = await SB.rpc('social_sugerencias', { cuantos: 30 }); if (error) throw error; L = await firmar(data || []); L.forEach(u => mot.set(u.user_id, u.motivo)); }
      const st = new Map(); if (L.length) (await q(SB.from('social_seguir').select('seguido,estado').eq('seguidor', ME.id).in('seguido', L.map(u => u.user_id)))).forEach(r => st.set(r.seguido, r.estado));
      box.innerHTML = (PQ.length < 2 ? '<div class="sec"><h2>Gente que quizá conozcas</h2></div>' : '') + (L.length ? `<div class="panel glass">${L.map(u => playerRow(u, btnSeguir(u.user_id, st.get(u.user_id), false, true))).join('')}</div>`
        : `<div class="empty glass panel"><b>${PQ.length >= 2 ? 'Nadie con ese nombre.' : 'Aún no hay sugerencias.'}</b>Invita a tus compañeros de partida a Banderín Social.<br><button class="btn primary" data-inv>Invitar</button></div>`);
      const inv = box.querySelector('[data-inv]'); if (inv) inv.onclick = () => share('Únete a Banderín Social y juguemos juntos', location.origin + '/social/');
    } catch (e) { box.innerHTML = `<div class="empty"><b>No se ha podido cargar.</b>${esc(errMsg(e))}</div>`; }
  }
  load();
}

// Tarjeta de una partida jugada: 18 hoyos como las de papel (birdie en círculo, bogey en cuadrado),
// con los puntos Stableford y el Medal. Usa el mismo cálculo de golpes recibidos que el juego en directo.
const MODS = { solo: ['Solo', 1, 0], stableford: ['Stableford', .95, 0], medal: ['Medal', .95, 0], match: ['Match play', 1, 1], nassau: ['Nassau', 1, 1], sindicato: ['Sindicato', 1, 1], skins: ['Skins', 1, 1], mejorbola: ['Mejor bola', .9, 1], fbstable: ['Stableford por parejas', .85, 0], mejorpeor: ['Mejor y peor', .9, 1], sumamejor: ['Suma y mejor', .9, 1], vegas: ['Las Vegas', .9, 1], sixes: ['Sixes', .9, 1] };
const PAR72 = [4, 5, 3, 4, 4, 3, 5, 4, 4, 4, 3, 5, 4, 4, 3, 4, 5, 4], SI72 = [7, 3, 15, 1, 11, 17, 5, 9, 13, 8, 16, 4, 2, 12, 18, 6, 10, 14];
const COLJ = ['#1F6B45', '#B8862B', '#2F5E8C', '#B3412E'];
function tarjetaHtml(d, campo, fecha) {
  if (!d || !d.juego) return '';
  const J = d.juego, mod = MODS[J.modalidad] || MODS.stableford, c = J.campo || {};
  const par = Array.isArray(c.par) && c.par.length === 18 ? c.par : PAR72, si = Array.isArray(c.si) && c.si.length === 18 ? c.si : SI72;
  const P = (J.jugadores || []).slice(0, 4), n = P.length; if (!n) return '';
  const G = P.map(() => Array(18).fill(null)); (d.golpes || []).forEach(x => { if (x.jugador < n && x.hoyo >= 1 && x.hoyo <= 18) G[x.jugador][x.hoyo - 1] = x.golpes; });
  const ph = i => Math.round((+P[i].h || 0) * mod[1]), minPh = Math.min(...P.map((_, i) => ph(i)));
  const recibe = i => mod[2] ? ph(i) - minPh : ph(i);
  const rec = (T, h) => T <= 0 ? 0 : Math.floor(T / 18) + (si[h] <= T % 18 ? 1 : 0);
  const net = (i, h) => G[i][h] == null ? null : G[i][h] - rec(recibe(i), h);
  const pts = (i, h) => net(i, h) == null ? null : Math.max(0, 2 + par[h] - net(i, h));
  const sum = (a) => a.reduce((s, x) => s + (x || 0), 0);
  const conPts = J.modalidad === 'solo' || J.modalidad === 'stableford';
  let cab = '';
  if (J.modalidad === 'solo') {
    const H = [...Array(18).keys()].filter(h => G[0][h] != null), pt = sum(H.map(h => pts(0, h))), br = sum(H.map(h => G[0][h])), np = sum(H.map(h => net(0, h) - par[h]));
    cab = `<div class="tjnum"><div><b class="big">${pt}</b><span>puntos Stableford</span></div><div><b>${np > 0 ? '+' + np : np === 0 ? 'Par' : '−' + Math.abs(np)}</b><span>Medal neto</span></div><div><b>${br}</b><span>golpes</span></div></div>`;
  } else cab = `<h3 class="serif tjres">${esc(String(d.resultado || '').replace(/^[^·]+· /, ''))}</h3>`;
  const celda = (g, p) => { if (g == null) return '<td class="nd">·</td>'; const k = g - p; return `<td><span class="${k <= -2 ? 'eg' : k === -1 ? 'bi' : k === 1 ? 'bo' : k >= 2 ? 'db' : ''}">${g}</span></td>`; };
  const hoja = (a) => { const H = [...Array(9).keys()].map(x => x + a);
    return `<table class="tj"><tr class="th"><td>Hoyo</td>${H.map(h => `<td>${h + 1}</td>`).join('')}<td>${a ? 'Vta' : 'Ida'}</td></tr>
    <tr class="tp"><td>Par</td>${H.map(h => `<td>${par[h]}</td>`).join('')}<td>${sum(H.map(h => par[h]))}</td></tr>
    ${P.map((p, i) => `<tr class="tg"><td style="color:${n > 1 ? COLJ[i] : 'inherit'}">${esc(n > 1 ? String(p.n).slice(0, 7) : 'Golpes')}</td>${H.map(h => celda(G[i][h], par[h])).join('')}<td class="tt">${H.some(h => G[i][h] != null) ? sum(H.map(h => G[i][h])) : '–'}</td></tr>` +
      (conPts && n === 1 ? `<tr class="tpt"><td>Puntos</td>${H.map(h => `<td>${pts(i, h) ?? ''}</td>`).join('')}<td>${sum(H.map(h => pts(i, h)))}</td></tr>` : '')).join('')}</table>`; };
  return `<div class="tjw"><div class="tjh"><p class="eb">${esc(mod[0])}</p><small>${esc(fecha ? when(fecha) : '')}</small></div><b class="tjc">${esc(c.n || campo || '')}</b>${cab}${hoja(0)}${hoja(9)}
    <p class="tjl"><span class="bi">3</span>Birdie <span class="bo">5</span>Bogey <span class="db">6</span>Doble o más</p></div>`;
}
// Modelo de una tarjeta guardada: par, golpes y puntos de cada jugador (mismo cálculo que el juego en directo).
function modeloT(d) {
  if (!d || !d.juego) return null;
  const J = d.juego, mod = MODS[J.modalidad] || MODS.stableford, c = J.campo || {};
  const par = Array.isArray(c.par) && c.par.length === 18 ? c.par : PAR72, si = Array.isArray(c.si) && c.si.length === 18 ? c.si : SI72;
  const P = (J.jugadores || []).slice(0, 4), n = P.length; if (!n) return null;
  const G = P.map(() => Array(18).fill(null)); (d.golpes || []).forEach(x => { if (x.jugador < n && x.hoyo >= 1 && x.hoyo <= 18) G[x.jugador][x.hoyo - 1] = x.golpes; });
  const ph = i => Math.round((+P[i].h || 0) * mod[1]), minPh = Math.min(...P.map((_, i) => ph(i)));
  const recibe = i => mod[2] ? ph(i) - minPh : ph(i);
  const rec = (T, h) => T <= 0 ? 0 : Math.floor(T / 18) + (si[h] <= T % 18 ? 1 : 0);
  const net = (i, h) => G[i][h] == null ? null : G[i][h] - rec(recibe(i), h);
  const pts = (i, h) => net(i, h) == null ? null : Math.max(0, 2 + par[h] - net(i, h));
  return { J, mod, c, par, P, n, G, net, pts };
}
const simb = (g, p) => { if (g == null) return '<i class="nd">·</i>'; const k = g - p; return `<i class="${k <= -2 ? 'eg' : k === -1 ? 'bi' : k === 1 ? 'bo' : k >= 2 ? 'db' : ''}">${g}</i>`; };
// Lámina de la publicación en el feed: verde, con la marca banderín, el resultado y los 18 hoyos.
function laminaHtml(i, autorId) {
  const M = modeloT(i.marcador); if (!M) return '';
  const k = Math.max(0, M.P.findIndex(p => p.u === autorId)), H = [...Array(18).keys()], jug = H.filter(h => M.G[k][h] != null);
  const bruto = jug.reduce((s, h) => s + M.G[k][h], 0), pt = jug.reduce((s, h) => s + (M.pts(k, h) || 0), 0), parT = M.par.reduce((a, b) => a + b, 0);
  const det = [(jug.length === 18 ? 18 : jug.length) + ' hoyos', 'par ' + parT, M.P[k].b ? 'barras ' + String(M.P[k].b).toLowerCase() : ''].filter(Boolean).join(' · ');
  const fila = a => { const R = [...Array(9).keys()].map(x => x + a), t = R.reduce((s, h) => s + (M.G[k][h] || 0), 0);
    return `<div class="lmf">${R.map(h => `<div><small>${h + 1}</small>${simb(M.G[k][h], M.par[h])}</div>`).join('')}<b>${t || '–'}</b></div>`; };
  return `<div class="lam"><div class="lmh"><span class="lmw">${BANDERA}banderín</span><p class="lmd">${esc(when(i.fecha)).toUpperCase()}</p>
    <div class="lmr"><div><h3>${esc(M.c.n || i.campo)}</h3><p>${esc(det).toUpperCase()}</p><span class="lmc">${esc(M.mod[0]).toUpperCase()}</span>
    ${M.n > 1 && i.marcador.resultado ? `<p class="lmres">${esc(String(i.marcador.resultado).replace(/^[^·]+· /, ''))}</p>` : ''}</div>
    <div class="lms" aria-label="${bruto} golpes, ${pt} puntos">${bruto}<sup>${pt}</sup></div></div></div>${fila(0)}${fila(9)}</div>`;
}
const TICK = '<svg class="tick" viewBox="0 0 24 24" width="17" height="17" role="img" aria-label="Cuenta verificada"><defs><linearGradient id="vg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#0B7236"/><stop offset="1" stop-color="#04522A"/></linearGradient></defs><path fill="url(#vg)" d="M12.00,1.00 L12.34,1.06 L12.68,1.23 L12.99,1.50 L13.28,1.84 L13.55,2.22 L13.79,2.61 L14.02,2.97 L14.24,3.27 L14.47,3.50 L14.72,3.63 L15.00,3.67 L15.32,3.62 L15.67,3.51 L16.07,3.35 L16.49,3.18 L16.93,3.03 L17.37,2.92 L17.78,2.89 L18.15,2.95 L18.47,3.10 L18.71,3.35 L18.88,3.69 L18.97,4.09 L19.01,4.54 L19.00,5.00 L18.97,5.46 L18.94,5.88 L18.94,6.26 L19.00,6.57 L19.12,6.83 L19.32,7.02 L19.61,7.17 L19.96,7.29 L20.38,7.39 L20.82,7.51 L21.27,7.64 L21.68,7.81 L22.03,8.03 L22.30,8.29 L22.46,8.60 L22.51,8.95 L22.45,9.32 L22.29,9.70 L22.06,10.08 L21.78,10.45 L21.48,10.80 L21.21,11.13 L20.99,11.43 L20.85,11.72 L20.80,12.00 L20.85,12.28 L20.99,12.57 L21.21,12.87 L21.48,13.20 L21.78,13.55 L22.06,13.92 L22.29,14.30 L22.45,14.68 L22.51,15.05 L22.46,15.40 L22.30,15.71 L22.03,15.97 L21.68,16.19 L21.27,16.36 L20.82,16.49 L20.38,16.61 L19.96,16.71 L19.61,16.83 L19.32,16.98 L19.12,17.17 L19.00,17.43 L18.94,17.74 L18.94,18.12 L18.97,18.54 L19.00,19.00 L19.01,19.46 L18.97,19.91 L18.88,20.31 L18.71,20.65 L18.47,20.90 L18.15,21.05 L17.78,21.11 L17.37,21.08 L16.93,20.97 L16.49,20.82 L16.07,20.65 L15.67,20.49 L15.32,20.38 L15.00,20.33 L14.72,20.37 L14.47,20.50 L14.24,20.73 L14.02,21.03 L13.79,21.39 L13.55,21.78 L13.28,22.16 L12.99,22.50 L12.68,22.77 L12.34,22.94 L12.00,23.00 L11.66,22.94 L11.32,22.77 L11.01,22.50 L10.72,22.16 L10.45,21.78 L10.21,21.39 L9.98,21.03 L9.76,20.73 L9.53,20.50 L9.28,20.37 L9.00,20.33 L8.68,20.38 L8.33,20.49 L7.93,20.65 L7.51,20.82 L7.07,20.97 L6.63,21.08 L6.22,21.11 L5.85,21.05 L5.53,20.90 L5.29,20.65 L5.12,20.31 L5.03,19.91 L4.99,19.46 L5.00,19.00 L5.03,18.54 L5.06,18.12 L5.06,17.74 L5.00,17.43 L4.88,17.17 L4.68,16.98 L4.39,16.83 L4.04,16.71 L3.62,16.61 L3.18,16.49 L2.73,16.36 L2.32,16.19 L1.97,15.97 L1.70,15.71 L1.54,15.40 L1.49,15.05 L1.55,14.68 L1.71,14.30 L1.94,13.92 L2.22,13.55 L2.52,13.20 L2.79,12.87 L3.01,12.57 L3.15,12.28 L3.20,12.00 L3.15,11.72 L3.01,11.43 L2.79,11.13 L2.52,10.80 L2.22,10.45 L1.94,10.08 L1.71,9.70 L1.55,9.32 L1.49,8.95 L1.54,8.60 L1.70,8.29 L1.97,8.03 L2.32,7.81 L2.73,7.64 L3.18,7.51 L3.62,7.39 L4.04,7.29 L4.39,7.17 L4.68,7.02 L4.88,6.83 L5.00,6.57 L5.06,6.26 L5.06,5.88 L5.03,5.46 L5.00,5.00 L4.99,4.54 L5.03,4.09 L5.12,3.69 L5.29,3.35 L5.53,3.10 L5.85,2.95 L6.22,2.89 L6.63,2.92 L7.07,3.03 L7.51,3.18 L7.93,3.35 L8.33,3.51 L8.68,3.62 L9.00,3.67 L9.28,3.63 L9.53,3.50 L9.76,3.27 L9.98,2.97 L10.21,2.61 L10.45,2.22 L10.72,1.84 L11.01,1.50 L11.32,1.23 L11.66,1.06 L12.00,1.00Z"/><rect x="8.6" y="6.2" width="1.4" height="11.6" rx=".7" fill="#fff"/><path fill="#fff" d="M9.5 6.4c2.7-.6 4 .9 6.5 1.2-1 2.2-2.6 2.5-6.5 2.6z"/></svg>';
const tick = p => p && p.verificado ? TICK : '';
const BANDERA = '<svg viewBox="0 0 16 20" width="13" height="16" aria-hidden="true"><path d="M2 1v18" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/><path d="M3 2h10l-3 3.5 3 3.5H3z" fill="currentColor"/></svg>';

// Estadísticas de alguien a partir de sus vueltas terminadas.
function estadisticasHtml(rondas, uid) {
  let vueltas = 0, hoyos = 0, eg = 0, bi = 0, pa = 0, bo = 0, db = 0, mejorG = null; const comp = [], porPar = {}, campos = {};
  rondas.forEach(r => { const M = modeloT(r.tarjeta); if (!M) return; const k = M.P.findIndex(p => p.u === uid); if (k < 0) return;
    vueltas++; const nom = M.c.n || r.campo; campos[nom] = (campos[nom] || 0) + 1; let tot = 0, pt = 0, n = 0;
    for (let h = 0; h < 18; h++) { const g = M.G[k][h]; if (g == null) continue; const d = g - M.par[h]; n++; tot += g; pt += M.pts(k, h) || 0;
      if (d <= -2) eg++; else if (d === -1) bi++; else if (d === 0) pa++; else if (d === 1) bo++; else db++;
      const x = porPar[M.par[h]] || [0, 0]; porPar[M.par[h]] = [x[0] + g, x[1] + 1];
      if (!mejorG || d < mejorG.d) mejorG = { d, h: h + 1, campo: nom, g, p: M.par[h] }; }
    hoyos += n; if (n === 18) comp.push({ campo: nom, fecha: r.fecha, g: tot, pt, id: r.partida }); });
  if (!vueltas) return '';
  const coma = x => String(x.toFixed(1)).replace('.', ','), pct = x => hoyos ? Math.round(x / hoyos * 100) : 0;
  const media = comp.length ? coma(comp.reduce((s, v) => s + v.g, 0) / comp.length) : '–', mpt = comp.length ? coma(comp.reduce((s, v) => s + v.pt, 0) / comp.length) : '–';
  const mejor = comp.length ? comp.reduce((a, b) => b.g < a.g ? b : a) : null;
  const barra = (t, n, c) => `<div class="stb"><div><span>${t}</span><em>${n} · ${pct(n)} %</em></div><i><b style="width:${Math.max(n ? 3 : 0, pct(n))}%;background:${c}"></b></i></div>`;
  return `<div class="stg"><div><b>${vueltas}</b><span>${vueltas === 1 ? 'vuelta' : 'vueltas'}</span></div><div><b>${media}</b><span>media de golpes</span></div><div><b>${mejor ? mejor.g : '–'}</b><span>mejor vuelta</span></div>
    <div><b>${mpt}</b><span>puntos Stableford de media</span></div><div><b>${bi + eg}</b><span>birdies o mejor</span></div></div>
  <div class="panel glass"><p class="eb">Tus hoyos · ${hoyos}</p>${barra('Eagle o mejor', eg, '#0F5A36')}${barra('Birdie', bi, 'var(--accent)')}${barra('Par', pa, '#6FA584')}${barra('Bogey', bo, '#E3CFA2')}${barra('Doble bogey o más', db, 'var(--crit)')}</div>
  <div class="panel glass"><p class="eb">Media por hoyo</p><div class="stp">${[3, 4, 5].map(p => `<div><b>${porPar[p] ? coma(porPar[p][0] / porPar[p][1]) : '–'}</b><span>en los par ${p}</span></div>`).join('')}</div>
    ${mejorG && mejorG.d < 0 ? `<p style="margin:10px 0 0">★ Mejor golpe: <b>${mejorG.d <= -3 ? 'albatros' : mejorG.d === -2 ? 'eagle' : 'birdie'}</b> en el hoyo ${mejorG.h} de ${esc(mejorG.campo)} (${mejorG.g} en un par ${mejorG.p})</p>` : ''}</div>
  ${comp.length ? `<div class="panel glass"><p class="eb">Vueltas de 18 hoyos</p>${comp.slice(0, 12).map(v => `<a class="row" href="#partida/${esc(v.id)}" style="color:inherit;text-decoration:none"><div class="grow"><b>${esc(v.campo)}</b><span>${esc(when(v.fecha))}</span></div><span style="color:var(--accent);margin-right:10px">${v.pt} pts</span><b class="serif" style="font-size:24px">${v.g}</b></a>`).join('')}</div>` : ''}
  <div class="panel glass"><p class="eb">Campos jugados · ${Object.keys(campos).length}</p>${Object.entries(campos).sort((a, b) => b[1] - a[1]).map(([c, n]) => `<div class="row"><div class="grow"><b>${esc(c)}</b></div><span>${n === 1 ? '1 vuelta' : n + ' vueltas'}</span></div>`).join('')}</div>`;
}
async function seccionPartidas(el, uid) {
  if (!el || !RED) return;
  const { data, error } = await SB.rpc('social_perfil_feed', { u: uid, cuantos: 60 });
  if (error) return;
  const items = data || [], prof = await perfilesDe(items.map(i => i.autor));
  let sigo = new Set(); try { (await q(SB.from('social_seguir').select('seguido').eq('seguidor', ME.id))).forEach(r => sigo.add(r.seguido)); } catch (e) { }
  el.innerHTML = `<div class="sec"><h2>Partidas</h2></div>` + (items.length ? items.map(i => itemHtml(i, prof, sigo, uid === ME.id)).join('') : `<div class="empty glass panel"><b>${uid === ME.id ? 'Aún no tienes partidas.' : 'Todavía no ha publicado partidas.'}</b>${uid === ME.id ? `<br><a class="btn primary" href="#jugar">⛳ Jugar ahora</a>` : ''}</div>`);
  el.querySelectorAll('[data-lk]').forEach(b => b.onclick = () => meGusta(b));
  el.querySelectorAll('[data-cm]').forEach(b => b.onclick = () => comentariosSheet(b.dataset.cm, n => { b.querySelector('span').textContent = n; }));
  el.querySelectorAll('[data-vis]').forEach(b => b.onclick = async () => { const pub = b.dataset.pub === '1';
    try { await q(SB.from('social_partidas').update({ oculta: !pub }).eq('id', b.dataset.vis)); toast(pub ? 'Publicada en el feed' : 'Ahora solo sale en tu perfil'); seccionPartidas(el, uid); } catch (e) { toast(errMsg(e)); } });
  el.querySelectorAll('[data-delv]').forEach(b => b.onclick = () => confirmSheet('¿Eliminar esta vuelta?', 'Se borran la tarjeta, los golpes, los me gusta y los comentarios. No se puede deshacer.', 'Eliminar', async () => {
    try { await q(SB.from('social_partidas').delete().eq('id', b.dataset.delv)); toast('Vuelta eliminada'); seccionPartidas(el, uid); } catch (e) { toast(errMsg(e)); } }));
}
async function seccionEstadisticas(el, uid, propia) {
  if (!el || !RED) return;
  let vis = 'seguidores';
  if (propia) { try { const r = await q(SB.from('social_perfiles').select('estadisticas').eq('user_id', uid).limit(1)); vis = (r[0] || {}).estadisticas || vis; } catch (e) { } }
  const { data, error } = await SB.rpc('social_estadisticas', { u: uid });
  const sel = propia ? `<label class="stv">Quién las ve <select class="pill" id="stvis">${[['yo', 'Solo yo'], ['seguidores', 'Mis seguidores'], ['todos', 'Todo el mundo']].map(([k, t]) => `<option value="${k}"${vis === k ? ' selected' : ''}>${t}</option>`).join('')}</select></label>` : '';
  const cuerpo = error ? '' : data == null ? `<div class="empty glass panel">${I.lock}<b>Sus estadísticas son privadas.</b>Esta persona solo las comparte con quien elige.</div>`
    : (estadisticasHtml(data, uid) || `<div class="empty glass panel"><b>${propia ? 'Aún no hay estadísticas.' : 'Todavía no hay vueltas.'}</b>${propia ? 'Juega una partida con el juego en directo y termínala: aquí saldrán tu media, tus birdies y tu mejor vuelta.' : ''}</div>`);
  el.innerHTML = `<div class="sec"><h2>Estadísticas</h2></div>${sel}${cuerpo}`;
  const s = el.querySelector('#stvis'); if (s) s.onchange = async () => { try { await q(SB.from('social_perfiles').update({ estadisticas: s.value }).eq('user_id', ME.id)); toast('Guardado'); } catch (e) { toast(errMsg(e)); } };
}

function pubHtml(i, prof, sigo, gestion) {
  PUBS.set(i.partida, i); const a = prof.get(i.autor) || { nombre: 'Jugador', user_id: i.autor };
    return `<article class="fcard glass panel pub"><div class="row fhead">${av(a, 'm')}<a class="grow" href="#jugador/${esc(i.autor)}"><b>${esc(a.usuario || a.nombre)}${tick(a)}</b><span class="pubc">${esc(i.campo)}</span><span>${esc(when(i.fecha))} · ${esc(hace(i.cuando))}</span></a>
      ${i.oculta ? '<span class="tag mute">Solo para ti</span>' : ''}${i.autor !== ME.id && !sigo.has(i.autor) ? btnSeguir(i.autor, null, false, true) : ''}${i.autor === ME.id ? `<button class="pmenu" data-pm="${esc(i.partida)}" data-oc="${i.oculta ? 1 : 0}" aria-label="Opciones de la publicación">•••</button>` : ''}</div>
      ${i.nota ? `<p class="pie">${esc(i.nota)}</p>` : ''}<a class="fbody" href="#partida/${esc(i.partida)}">${laminaHtml(i, i.autor)}</a>
      <div class="react"><button class="lk${i.me_gusta ? ' on' : ''}" data-lk="${esc(i.partida)}" aria-pressed="${!!i.me_gusta}" aria-label="Me gusta">${I.heart}<span>${i.likes}</span></button>
      <button data-cm="${esc(i.partida)}" aria-label="Comentarios">${I.bubble}<span>${i.comentarios}</span></button><small style="color:var(--muted)">${i.comentarios === 1 ? '1 comentario' : i.comentarios + ' comentarios'}</small>
      <button class="shr" data-shr="${esc(i.partida)}" aria-label="Compartir la tarjeta como imagen">${I.share}</button></div>
      <p class="publ">${i.likes === 0 ? 'Sé el primero en darle me gusta' : i.likes === 1 ? 'A 1 golfista le gusta esto' : 'A ' + i.likes + ' golfistas les gusta esto'}</p>
</article>`; }
function itemHtml(i, prof, sigo, gestion) { if (i.tipo === 'jugada' && i.marcador && i.marcador.juego) return pubHtml(i, prof, sigo, gestion); const a = prof.get(i.autor) || { nombre: 'Jugador', user_id: i.autor }, jug = i.tipo === 'jugada';
    const libres = i.libres === 0 ? 'Completa' : i.libres === 1 ? '1 plaza' : i.libres + ' plazas';
    return `<article class="fcard glass panel"><div class="row fhead">${av(a, 'm')}<a class="grow" href="#jugador/${esc(i.autor)}"><b>${esc(a.nombre)}</b><span>${[i.provincia, hace(i.cuando)].filter(Boolean).map(esc).join(' · ')}</span></a>
      <span class="tag ${jug ? 'gold' : ''}">${jug ? 'Jugada' : i.torneo ? 'Busca pareja · Torneo' : 'Busca gente'}</span></div>
      <a class="fbody" href="#partida/${esc(i.partida)}">${jug ? (i.marcador && i.marcador.juego ? marcadorHtml(i.marcador, i.campo, i.fecha) : `<h3 class="serif">${esc(i.resultado || 'Partida terminada')}</h3><p class="meta">${esc(i.campo)} · ${esc(when(i.fecha))}</p>`)
        : `<h3 class="serif">${esc(i.torneo || i.campo)}</h3><p class="meta">${i.torneo ? esc(i.campo) + ' · ' : ''}${esc(when(i.fecha))}${i.hora ? ' · ' + esc(hhmm(i.hora)) : ''} · <b>${libres}</b>${i.precio != null ? ' · ' + esc(precioTxt(i)) : ''}</p>${i.nota ? `<p class="note">${esc(i.nota)}</p>` : ''}`}</a>
      <div class="react"><button class="lk${i.me_gusta ? ' on' : ''}" data-lk="${esc(i.partida)}" aria-pressed="${!!i.me_gusta}" aria-label="Me gusta">${I.heart}<span>${i.likes}</span></button>
      <button data-cm="${esc(i.partida)}" aria-label="Comentarios">${I.bubble}<span>${i.comentarios}</span></button>
      ${jug ? '' : `<a class="btn primary sm" style="margin-left:auto" href="#partida/${esc(i.partida)}">${i.libres > 0 ? 'Unirme' : 'Ver'}</a>`}</div></article>`; }

const PUBS = new Map();
function laminaCanvas(i) {
  const M = modeloT(i.marcador); if (!M) return null;
  const k = Math.max(0, M.P.findIndex(p => p.u === i.autor)), H = [...Array(18).keys()], jug = H.filter(h => M.G[k][h] != null);
  const bruto = jug.reduce((s, h) => s + M.G[k][h], 0), pt = jug.reduce((s, h) => s + (M.pts(k, h) || 0), 0), parT = M.par.reduce((a, b) => a + b, 0);
  const W = 1170, Ht = 1020, S = W / 390, cv = document.createElement('canvas'); cv.width = W; cv.height = Ht; const x = cv.getContext('2d');
  const F = (w, z) => `${w} ${z * S}px -apple-system, "Instrument Sans", system-ui, sans-serif`;
  x.fillStyle = '#FAF7EE'; x.fillRect(0, 0, W, Ht);
  const r = 20 * S, X0 = 12 * S, Y0 = 12 * S, LW = W - 2 * X0, LH = Ht - 2 * Y0;
  x.save(); x.beginPath(); x.roundRect(X0, Y0, LW, LH, r); x.clip();
  const g = x.createLinearGradient(X0, Y0, X0 + LW, Y0 + 560); g.addColorStop(0, '#2B6E4A'); g.addColorStop(1, '#163D2B'); x.fillStyle = g; x.fillRect(X0, Y0, LW, LH);
  x.fillStyle = '#FAF7EE'; x.textBaseline = 'alphabetic';
  x.font = F(700, 15); x.textAlign = 'right'; x.fillText('banderín', X0 + LW - 16 * S, Y0 + 32 * S);
  x.textAlign = 'left'; x.globalAlpha = .85; x.font = F(700, 11); x.fillText(when(i.fecha).toUpperCase(), X0 + 16 * S, Y0 + 120 * S); x.globalAlpha = 1;
  x.font = F(700, 20); const nom = (M.c.n || i.campo); x.fillText(nom.length > 26 ? nom.slice(0, 25) + '…' : nom, X0 + 16 * S, Y0 + 146 * S);
  x.globalAlpha = .85; x.font = F(600, 11); x.fillText(((jug.length === 18 ? 18 : jug.length) + ' HOYOS · PAR ' + parT + (M.P[k].b ? ' · BARRAS ' + String(M.P[k].b).toUpperCase() : '')), X0 + 16 * S, Y0 + 166 * S); x.globalAlpha = 1;
  x.font = F(700, 10); const mt = M.mod[0].toUpperCase(), mw = x.measureText(mt).width + 16 * S;
  x.fillStyle = 'rgba(255,255,255,.18)'; x.beginPath(); x.roundRect(X0 + 16 * S, Y0 + 176 * S, mw, 20 * S, 10 * S); x.fill(); x.fillStyle = '#FAF7EE'; x.fillText(mt, X0 + 24 * S, Y0 + 190 * S);
  x.textAlign = 'right'; x.font = F(700, 15); x.fillStyle = '#C9A96B'; const pw = x.measureText(String(pt)).width; x.fillText(String(pt), X0 + LW - 16 * S, Y0 + 150 * S);
  x.fillStyle = '#FAF7EE'; x.font = F(700, 50); x.fillText(String(bruto), X0 + LW - 20 * S - pw, Y0 + 192 * S);
  const fila = (a, y) => { x.fillStyle = 'rgba(0,0,0,.12)'; x.fillRect(X0, y, LW, 56 * S); x.fillStyle = 'rgba(250,247,238,.18)'; x.fillRect(X0, y, LW, 1);
    const cw = (LW - 56 * S) / 9; let tot = 0;
    for (let n = 0; n < 9; n++) { const h = a + n, cx = X0 + 6 * S + cw * n + cw / 2, gg = M.G[k][h]; x.textAlign = 'center';
      x.fillStyle = 'rgba(250,247,238,.7)'; x.font = F(600, 10); x.fillText(String(h + 1), cx, y + 16 * S);
      if (gg == null) continue; tot += gg; const d = gg - M.par[h], cy = y + 36 * S; x.strokeStyle = '#FAF7EE'; x.lineWidth = 1.4 * S;
      if (d <= -1) { x.beginPath(); x.arc(cx, cy, 12 * S, 0, 7); x.stroke(); if (d <= -2) { x.beginPath(); x.arc(cx, cy, 15 * S, 0, 7); x.stroke(); } }
      else if (d >= 1) { x.beginPath(); x.roundRect(cx - 12 * S, cy - 12 * S, 24 * S, 24 * S, 4 * S); x.stroke(); if (d >= 2) { x.beginPath(); x.roundRect(cx - 15 * S, cy - 15 * S, 30 * S, 30 * S, 6 * S); x.stroke(); } }
      x.fillStyle = '#FAF7EE'; x.font = F(600, 15); x.fillText(String(gg), cx, cy + 5 * S); }
    x.fillStyle = 'rgba(250,247,238,.25)'; x.fillRect(X0 + LW - 50 * S, y + 11 * S, 1, 34 * S);
    x.fillStyle = '#FAF7EE'; x.font = F(700, 22); x.textAlign = 'center'; x.fillText(tot ? String(tot) : '–', X0 + LW - 25 * S, y + 36 * S); };
  fila(0, Y0 + 214 * S); fila(9, Y0 + 270 * S);
  x.restore(); return cv;
}
document.addEventListener('click', async e => {
  const b = e.target.closest('[data-shr]'); if (!b) return; e.preventDefault();
  const i = PUBS.get(b.dataset.shr), cv = i && laminaCanvas(i); if (!cv) return;
  const blob = await new Promise(r => cv.toBlob(r, 'image/png')), nombre = 'banderin-' + (i.fecha || 'vuelta') + '.png';
  const f = new File([blob], nombre, { type: 'image/png' });
  if (navigator.canShare && navigator.canShare({ files: [f] })) { try { await navigator.share({ files: [f], title: 'Mi vuelta en ' + i.campo }); } catch (er) { } return; }
  const a = document.createElement('a'); a.href = URL.createObjectURL(blob); a.download = nombre; a.click(); setTimeout(() => URL.revokeObjectURL(a.href), 2000); toast('Imagen descargada');
});

const marcadorHtml = (m, campo, fecha) => m && m.juego ? tarjetaHtml(m, campo, fecha) : '';

// Partida ya jugada: quién la jugó, la tarjeta de los 18 hoyos y, fuera, me gusta y comentarios.
function vPublicacion(p, t) {
  const a = p.autorP || {};
  view.innerHTML = backBtn() + `<div class="row" style="border:0;margin-top:10px">${av(a, 'm')}<a class="grow" href="#jugador/${esc(p.autor)}"><b>${esc(a.nombre || '')}</b><span>${a.usuario ? '@' + esc(a.usuario) : ''}${p.oculta ? ' · Solo para ti' : ''}</span></a></div>
    <div class="panel glass">${tarjetaHtml(t, p.campo, p.fecha)}</div>
    ${p.oculta ? '' : '<div id="reac"></div>'}
    ${p.mia ? `<button class="btn ${p.oculta ? 'gold' : 'ghost'} block" id="vis" style="margin-top:12px">${p.oculta ? 'Publicar en el feed' : 'Quitar del feed (solo para mí)'}</button>` : ''}
    ${p.mia || (p.yo && p.yo.estado === 'aceptada') ? `<a class="btn soft block" href="#juego/${esc(p.id)}" style="margin-top:8px">Ver el juego en directo</a>` : ''}
    <div class="more smore">${p.mia ? '<button data-del>Borrar partida</button>' : '<button data-report>Denunciar</button>'}</div>`;
  if (!p.oculta) reacciones(view.querySelector('#reac'), p);
  const v = view.querySelector('#vis'); if (v) v.onclick = async () => { try { await q(SB.from('social_partidas').update({ oculta: !p.oculta }).eq('id', p.id)); toast(p.oculta ? 'Publicada en el feed' : 'Ahora solo la ves tú'); vPartida(p.id); } catch (e) { toast(errMsg(e)); } };
  const del = view.querySelector('[data-del]'); if (del) del.onclick = () => confirmSheet('¿Borrar la partida?', 'Se borran también la tarjeta, los me gusta y los comentarios. No se puede deshacer.', 'Borrar', async () => { try { await q(SB.from('social_partidas').delete().eq('id', p.id)); toast('Partida borrada'); location.hash = '#perfil'; } catch (e) { toast(errMsg(e)); } });
  const rp = view.querySelector('[data-report]'); if (rp) rp.onclick = () => report(p.autor, p.id);
}

// «Jugar ahora»: partida de hoy, cerrada y solo para ti; abre el juego en directo. Al terminar eliges publicarla o no.
function vJugar() {
  setTab('publicar');
  if (!MYP) { view.innerHTML = `<div class="empty glass panel" style="margin-top:14px"><b>Primero, tu perfil de jugador.</b><br><a class="btn primary" href="#perfil/editar">Crear mi perfil</a></div>`; return; }
  view.innerHTML = `<section class="shero"><p class="eb">Jugar ahora</p><h1>¿Dónde juegas?</h1><p>Empieza ya el marcador en directo con quien estés. Nadie la ve hasta que, al terminar, decidas publicarla.</p></section>
  <form id="jf" class="panel glass" novalidate>
    <div class="field"><span>Campo</span><input class="in" id="jc" required maxlength="80" placeholder="Escribe el club" autocomplete="off"><div class="sugg glass" id="js" hidden></div></div>
    <p class="err" id="jerr" hidden></p><button class="btn primary block" type="submit">⛳ Empezar a jugar</button>
    <p class="lede" style="margin:10px 0 0;font-size:13px">Después eliges la modalidad, los jugadores y sus hándicaps.</p></form>
  <p class="lede" style="text-align:center;margin-top:12px"><a href="#publicar">¿Buscas gente para otro día? Publica una partida</a></p>`;
  const f = view.querySelector('#jf'), c = f.querySelector('#jc'), sg = f.querySelector('#js');
  c.oninput = () => { const L = findClubs(c.value); sg.hidden = !L.length; sg.innerHTML = clubSugg(L); };
  sg.onclick = e => { const b = e.target.closest('[data-c]'); if (!b) return; c.value = b.dataset.c; sg.hidden = true; };
  f.onsubmit = async e => {
    e.preventDefault(); const campo = c.value.trim(), er = f.querySelector('#jerr'); er.hidden = true;
    if (campo.length < 2) { er.hidden = false; er.textContent = 'Escribe el campo.'; return; }
    const btn = f.querySelector('button'); btn.disabled = true;
    const d = new Date(), hora = pad(d.getHours()) + ':' + pad(d.getMinutes());
    try {
      const r = await q(SB.from('social_partidas').insert({ campo, provincia: CLUBS.get(campo) || MYP.provincia || null, fecha: TODAY, hora, tipo: 'partida', plazas: 1, precio: 0, cerrada: true, oculta: true, solo_amigos: false }).select('id'));
      location.hash = '#juego/' + r[0].id;
    } catch (e2) { er.hidden = false; er.textContent = errMsg(e2); btn.disabled = false; }
  };
}

// ───────── Solo con cuenta ─────────
function vGate() {
  setTab('');
  view.innerHTML = `<section class="shero gate"><p class="eb">Banderín Social</p><h1>Encuentra con quién jugar.</h1>
    <p>Social es para golfistas con cuenta de Banderín. Entra o crea tu cuenta gratis en un minuto.</p>
    <ul><li><i>1</i><span><b>Partidas abiertas</b> en tu zona, filtradas por tu hándicap.</span></li><li><i>2</i><span><b>Busca pareja</b> para los torneos por parejas de Banderín.</span></li><li><i>3</i><span><b>Amigos y perfil de jugador</b>, con tu contacto solo para quien tú quieras.</span></li></ul>
    <div class="acts"><button class="btn gold" data-login>Entrar</button><a class="btn ghost" href="/#perfil">Crear cuenta gratis</a></div></section>
    <p class="lede" style="text-align:center;margin-top:14px">Hay que tener al menos 16 años.</p><div id="esc"></div>`;
  window.BanderinEscaparate && window.BanderinEscaparate($('#esc'), { titulo: true });
}
function vPreparando() {
  setTab('');
  view.innerHTML = `<div class="empty glass panel" style="margin-top:18px"><b>Social se está preparando.</b>Muy pronto podrás crear tu perfil de jugador y publicar partidas.<br><button class="btn ghost" id="lo">Cerrar sesión</button></div>`;
  $('#lo').onclick = () => SB.auth.signOut();
}

// ───────── Navegación ─────────
// Juego en directo (juego.js): lo que necesita de aquí
const bjCtx = () => ({ SB, ME, toast, isMissing, errMsg, share, backBtn, partida, openSheet, closeSheet, url: CU.url, key: CU.key });
async function route() {
  const h = decodeURIComponent(location.hash.slice(1)) || (RED ? 'feed' : 'partidas');
  const [v, ...rest] = h.split('/'); const arg = rest.join('/');
  window.scrollTo(0, 0); clearInterval(CHAT);
  if (window.BJ && v === 'directo') { setTab(''); await window.BJ.publico(view, arg, bjCtx()); $('#fab').hidden = true; return; }
  if (window.BJ && v === 'juego' && arg === 'demo') { setTab(''); await window.BJ.vista(view, 'demo', bjCtx()); $('#fab').hidden = true; return; }
  if (!ME || !SB) { vGate(); view.focus({ preventScroll: true }); return; }
  if (NOSQL) { vPreparando(); return; }
  try {
    if (v === 'partida') await vPartida(arg);
    else if (v === 'publicar') vPublicar(arg);
    else if (v === 'juego' && window.BJ) { setTab(''); await window.BJ.vista(view, arg, bjCtx()); }
    else if (v === 'jugadores') await vJugadores(arg || null);
    else if (v === 'jugador') await vJugador(arg);
    else if (v === 'feed' && RED) await vFeed(arg);
    else if (v === 'jugar') vJugar();
    else if ((v === 'seguidores' || v === 'siguiendo') && RED) await vLista(v, arg);
    else if (v === 'mias') await vMias();
    else if (v === 'perfil') await vPerfil(arg);
    else await vPartidas();
    if (v === 'partida' || v === 'jugador' || v === 'juego' || v === 'seguidores' || v === 'siguiendo') $('#fab').hidden = true;
  } catch (e) { console.error(e); view.innerHTML = `<div class="empty"><b>Algo ha fallado.</b>${esc(errMsg(e))}</div>`; }
  view.focus({ preventScroll: true });
}
addEventListener('hashchange', route);
async function refresh() {
  try { await estado(); } catch (e) { console.error(e); }
  DEMO = false; chrome(); badges();
}
async function start() {
  if (!SB) { chrome(); route(); return; }
  const { data } = await SB.auth.getSession(); ME = data.session ? data.session.user : null;
  await refresh(); route();
  SB.auth.onAuthStateChange(async (ev, session) => {
    const u = session ? session.user : null;
    if ((u && u.id) === (ME && ME.id)) return;
    ME = u; await refresh();
    route(); // ya no se fuerza el formulario: el perfil se pide solo al publicar, unirse o añadir amigos
  });
}
start();
})();
