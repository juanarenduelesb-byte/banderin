// Correo de respaldo de reservas y bonos (profesores y caddies). Solo lo llama la base de datos con la llave
// compartida SOCIAL_AVISO_SECRETO, y solo para quien no tiene la app con avisos (social_priv.social_correo_reserva).
// Los demás avisos de Social siguen siendo solo push.
import { json, readJson, normEmail, enabled, sendMail, mailShell, h1, para, button, bullets } from '../../../lib/avisos.js';

async function igual(a, b) {
  const e = new TextEncoder();
  const [x, y] = await Promise.all([crypto.subtle.digest('SHA-256', e.encode(a)), crypto.subtle.digest('SHA-256', e.encode(b))]);
  const u = new Uint8Array(x), v = new Uint8Array(y);
  let d = 0;
  for (let i = 0; i < u.length; i++) d |= u[i] ^ v[i];
  return d === 0;
}
const limpio = (v, n) => String(v == null ? '' : v).replace(/[\u0000-\u001f\u007f<>]/g, ' ').replace(/\s+/g, ' ').trim().slice(0, n);

export function redactar(tipo, q) {
  switch (tipo) {
    case 'solicitud': return [q + ' quiere reservar contigo', 'Tienes una reserva por contestar.', 'Acéptala o recházala en la app. Si no contestas en 24 horas, caduca y la hora vuelve a quedar libre.'];
    case 'aceptada': return ['Reserva confirmada con ' + q, 'Reserva confirmada.', q + ' ha aceptado tu reserva. Se paga en el campo.'];
    case 'elegido': return [q + ' te ha elegido de caddie', 'Tienes una vuelta confirmada.', q + ' ha aceptado tu oferta. Se paga en el campo.'];
    case 'rechazada': return [q + ' no puede a esa hora', 'Esa hora no puede ser.', q + ' no puede en ese hueco. Elige otra hora en la app.'];
    case 'cancelada': return ['Reserva cancelada', 'Reserva cancelada.', q + ' ha cancelado esta reserva.'];
    case 'caducada': return ['Tu reserva ha caducado', 'No ha contestado a tiempo.', q + ' no ha contestado en 24 horas y la solicitud ha caducado. No has pagado nada. Prueba otra hora.'];
    case 'recordatorio': return ['Recordatorio: reserva con ' + q, 'Tienes una reserva muy pronto.', 'Si no puedes ir, cancélala en la app cuanto antes.'];
    case 'notas': return [q + ' te ha dejado las notas de la clase', 'Ya tienes las notas de tu clase.', 'Ábrelas en la app: lo que habéis trabajado y los deberes.'];
    case 'bono_pedido': return [q + ' quiere un bono', 'Te piden un bono.', 'Cuando te lo pague en el campo, actívalo en la app y ya podrá gastar las clases.'];
    case 'bono_activo': return ['Tu bono ya está activo', 'Tu bono ya está activo.', 'Ya puedes reservar clases con él en la app.'];
  }
  return null;
}

export async function onRequestPost({ request, env }) {
  const llave = String(env.SOCIAL_AVISO_SECRETO || '');
  if (llave.length < 24 || !(await igual(llave, request.headers.get('X-Aviso-Secreto') || ''))) return json({ error: 'llave' }, 401);
  const d = await readJson(request, 4000);
  const para_ = d && normEmail(d.para);
  const m = d && redactar(d.tipo, limpio(d.quien, 40) || 'Un jugador');
  if (!para_ || !m) return json({ error: 'datos' }, 400);
  if (!enabled(env)) return json({ ok: false, error: 'apagado' }, 503);
  const origin = String(env.SITE_URL || 'https://banderin.es').replace(/\/+$/, '');
  const datos = [limpio(d.concepto, 80), limpio(d.cuando, 30), limpio(d.lugar, 80)].filter(Boolean);
  const app = 'https://apps.apple.com/es/app/bander%C3%ADn/id6841592290';
  try {
    await sendMail(env, { to: para_, subject: m[0],
      htmlBody: mailShell({ lang: 'es', origin, title: m[0], pre: m[2], eyebrow: 'Reservas', inner: h1(m[1]) + para(m[2]) + bullets(datos) + button(app, 'Abrir Banderín'),
        footer: 'Te escribimos porque no tienes los avisos de la app en el móvil.<br>Si los activas, dejarán de llegarte estos correos. También puedes apagarlos en «Editar perfil».' }),
      text: [m[1], m[2], ...datos, app].join('\n\n') });
  } catch (e) { return json({ ok: false, error: 'correo' }, 502); }
  return json({ ok: true });
}
