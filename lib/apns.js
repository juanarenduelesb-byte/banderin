// Banderín - notificaciones push a la app de iPhone (Apple Push Notification service).
// Firma con la llave .p8 de Apple (ES256) usando WebCrypto, sin librerías.
// Variables en Cloudflare Pages: APNS_KEY (texto de la llave .p8, secreto), APNS_KEY_ID, APNS_TEAM_ID
// y APNS_TOPIC (opcional; por defecto es.banderin.app). Sin ellas no se envía nada.

const b64url = buf => btoa(String.fromCharCode(...new Uint8Array(buf))).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
const b64urlTxt = s => b64url(new TextEncoder().encode(s));

let cache = { jwt: '', creado: 0, kid: '' };

export function apnsActivo(env) {
  return !!(env.APNS_KEY && env.APNS_KEY_ID && env.APNS_TEAM_ID);
}

async function llave(pem) {
  const der = Uint8Array.from(atob(String(pem).replace(/-----[^-]+-----/g, '').replace(/\s+/g, '')), c => c.charCodeAt(0));
  return crypto.subtle.importKey('pkcs8', der, { name: 'ECDSA', namedCurve: 'P-256' }, false, ['sign']);
}

// Apple pide renovar el token entre 20 y 60 minutos; se reutiliza 40.
export async function tokenApns(env, ahora = Date.now()) {
  if (cache.jwt && cache.kid === env.APNS_KEY_ID && ahora - cache.creado < 40 * 60 * 1000) return cache.jwt;
  const cab = b64urlTxt(JSON.stringify({ alg: 'ES256', kid: env.APNS_KEY_ID }));
  const cuerpo = b64urlTxt(JSON.stringify({ iss: env.APNS_TEAM_ID, iat: Math.floor(ahora / 1000) }));
  const firma = await crypto.subtle.sign({ name: 'ECDSA', hash: 'SHA-256' }, await llave(env.APNS_KEY), new TextEncoder().encode(cab + '.' + cuerpo));
  cache = { jwt: cab + '.' + cuerpo + '.' + b64url(firma), creado: ahora, kid: env.APNS_KEY_ID };
  return cache.jwt;
}

const TOKEN = /^[0-9a-f]{64,200}$/;

/** Envía el mismo aviso a cada dispositivo. Devuelve { enviados, invalidos: [tokens que Apple ya no acepta] }. */
export async function enviarPush(env, dispositivos, aviso, f = fetch) {
  const lista = (Array.isArray(dispositivos) ? dispositivos : []).filter(d => d && TOKEN.test(String(d.t || ''))).slice(0, 10);
  if (!apnsActivo(env) || !lista.length) return { enviados: 0, invalidos: [] };
  const jwt = await tokenApns(env);
  const topic = env.APNS_TOPIC || 'es.banderin.app';
  // Sonido de cada persona: drive.caf, hierro.caf, putt.caf (van dentro de la app) o el normal del iPhone.
  const SONIDOS = { drive: 'drive.caf', hierro: 'hierro.caf', putt: 'putt.caf' };
  const carga = s => JSON.stringify({
    aps: { alert: { title: aviso.titulo, body: aviso.texto }, sound: SONIDOS[s] || 'default', 'thread-id': aviso.hilo || 'social', 'mutable-content': 1 },
    tipo: aviso.tipo, ...(aviso.id ? { id: aviso.id } : {}),
  });
  let enviados = 0; const invalidos = [];
  await Promise.all(lista.map(async d => {
    const host = d.e === 'pruebas' ? 'https://api.sandbox.push.apple.com' : 'https://api.push.apple.com';
    try {
      const r = await f(host + '/3/device/' + d.t, {
        method: 'POST', body: carga(d.s),
        headers: { authorization: 'bearer ' + jwt, 'apns-topic': topic, 'apns-push-type': 'alert', 'apns-priority': '10', 'content-type': 'application/json' },
      });
      if (r.status === 200) enviados++;
      else if (r.status === 410 || r.status === 400) invalidos.push(d.t);
    } catch (e) { /* un fallo de red no rompe el correo */ }
  }));
  return { enviados, invalidos };
}
