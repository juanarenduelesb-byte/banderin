// Banderín Social - notificaciones push al iPhone (mensajes, solicitudes, seguidores, me gusta, comentarios,
// partidas cerca y de quien sigues). Solo lo llama la base de datos (Supabase, pg_net) con la llave
// compartida SOCIAL_AVISO_SECRETO; un navegador no puede usarlo. Ver db/migracion-2026-12-01-avisos.sql.
import { json, readJson } from '../../../lib/avisos.js';
import { enviarPush } from '../../../lib/apns.js';

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const TIPOS = new Set(['mensaje', 'solicitud', 'aceptada', 'seguidor', 'me_gusta', 'comentario', 'cerca', 'seguidos', 'busco', 'pool', 'caddie']);
const ABRIR = new Set(['partida', 'perfil', 'directo', 'pool', 'caddie']);
const limpio = (v, n) => String(v == null ? '' : v).replace(/[\u0000-\u001f\u007f]/g, ' ').replace(/\s+/g, ' ').trim().slice(0, n);

async function igual(a, b) {
  const e = new TextEncoder();
  const [x, y] = await Promise.all([crypto.subtle.digest('SHA-256', e.encode(a)), crypto.subtle.digest('SHA-256', e.encode(b))]);
  const u = new Uint8Array(x), v = new Uint8Array(y);
  let d = 0;
  for (let i = 0; i < u.length; i++) d |= u[i] ^ v[i];
  return d === 0;
}

export async function onRequestPost({ request, env }) {
  const llave = String(env.SOCIAL_AVISO_SECRETO || '');
  if (llave.length < 24 || !(await igual(llave, request.headers.get('X-Aviso-Secreto') || ''))) return json({ error: 'llave' }, 401);
  const d = await readJson(request, 60000);
  if (!d || !TIPOS.has(d.tipo) || !ABRIR.has(d.abrir) || !UUID.test(String(d.id || ''))) return json({ error: 'datos' }, 400);
  const disp = (Array.isArray(d.dispositivos) ? d.dispositivos : []).slice(0, 400);
  // Se manda en tandas de 10 (enviarPush no acepta más por llamada).
  let enviados = 0, invalidos = 0;
  for (let i = 0; i < disp.length; i += 10) {
    const r = await enviarPush(env, disp.slice(i, i + 10), {
      titulo: limpio(d.titulo, 80), texto: limpio(d.texto, 180),
      tipo: d.abrir, id: String(d.id), hilo: d.abrir === 'directo' ? 'dm-' + d.id : d.tipo === 'mensaje' ? 'chat-' + d.id : 'social',
    });
    enviados += r.enviados; invalidos += r.invalidos.length;
  }
  return json({ ok: true, enviados, invalidos });
}
