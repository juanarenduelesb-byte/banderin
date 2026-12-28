// Perfil público de un profesor o caddie: banderin.es/pro/<usuario>. Es el enlace que pone en Instagram o WhatsApp.
// Solo sale quien ha encendido «Página en la web» en su perfil (social_pros.web); los datos vienen de social_pro_publico().
import { pagina, esc } from '../../lib/pagina.js';

const SB = 'https://jdyawzbvxucamibbqdzg.supabase.co';
const KEY = 'sb_publishable_hepM5qxH6v3oaICMJLnPLw_Ynz7d7hw';   // pública por diseño, la misma de site/cuenta-config.js
const DIAS = { 2: 'lunes', 3: 'martes', 4: 'miércoles', 5: 'jueves', 6: 'viernes', 7: 'sábado', 1: 'domingo' };
const llamar = (ruta, cuerpo) => fetch(SB + ruta, { method: 'POST', headers: { apikey: KEY, 'Content-Type': 'application/json' }, body: JSON.stringify(cuerpo) });
const euros = n => Number(n) + ' €';
const lista = a => a.length < 2 ? a.join('') : a.slice(0, -1).join(', ') + ' y ' + a[a.length - 1];

function bloque(p, varios) {
  const caddie = p.rol === 'caddie';
  const tarifas = (Array.isArray(p.tarifas) && p.tarifas.length) ? p.tarifas : [{ nombre: caddie ? '18 hoyos' : 'Clase', precio: p.precio, minutos: caddie ? 270 : 60 }];
  const dias = [2, 3, 4, 5, 6, 7, 1].filter(d => (p.dias || []).includes(String(d))).map(d => DIAS[d]);
  return (p.bio || (p.especialidades || []).length ? '<section><h2>' + (varios ? (caddie ? 'Como caddie' : 'Como profesor') : 'Sobre mí') + '</h2>' + (p.bio ? '<p>' + esc(p.bio) + '</p>' : '') +
      ((p.especialidades || []).length ? '<div class="chips">' + p.especialidades.map(e => '<span>' + esc(e) + '</span>').join('') + '</div>' : '') + '</section>' : '') +
    '<section><h2>' + (varios && caddie ? 'Tarifas de caddie' : 'Tarifas') + '</h2><ul>' + tarifas.map(t => {
      const d = [t.clases > 1 ? t.clases + ' clases de ' + t.minutos + ' min' : t.minutos + ' min', t.plazas > 1 ? 'grupo de hasta ' + t.plazas + ', precio por persona' : ''].filter(Boolean).join(' · ');
      return '<li><span>' + esc(t.nombre) + '<small>' + esc(d) + '</small></span><b>' + esc(euros(t.precio)) + '</b></li>';
    }).join('') + '</ul></section>' +
    '<section><h2>Datos</h2><ul>' + [
      p.nota != null ? ['Valoración', String(p.nota).replace('.', ',') + ' de 5 (' + p.resenas + (p.resenas === 1 ? ' reseña)' : ' reseñas)')] : null,
      p.anios ? ['Experiencia', p.anios + (p.anios === 1 ? ' año' : ' años')] : null,
      p.club ? ['Campo', p.club] : null, p.zona ? ['Zona', p.zona] : null, p.idiomas ? ['Idiomas', p.idiomas] : null,
      dias.length ? ['Días', lista(dias)] : null, ['Pago', 'En el campo'],
    ].filter(Boolean).map(x => '<li><span class="gris">' + x[0] + '</span><span style="text-align:right">' + esc(x[1]) + '</span></li>').join('') + '</ul></section>';
}

export async function onRequestGet({ request, params }) {
  const usuario = String(params.usuario || '').toLowerCase();
  const origin = new URL(request.url).origin;
  let d = null, fallo = false;
  if (/^[a-z0-9._]{2,30}$/.test(usuario)) {
    try {
      const r = await llamar('/rest/v1/rpc/social_pro_publico', { p_usuario: usuario });
      if (r.ok) d = await r.json(); else fallo = true;
    } catch (e) { fallo = true; }
  }
  const url = origin + '/pro/' + encodeURIComponent(usuario);
  if (!d || !Array.isArray(d.perfiles) || !d.perfiles.length) {
    return pagina({ url, titulo: 'Banderín', desc: 'Profesores y caddies de golf en Banderín.', imagen: origin + '/og.jpg', estado: fallo ? 503 : 404, cache: fallo ? 0 : 60, boton: 'Descargar Banderín',
      cuerpo: '<div class="cab"><h1>' + (fallo ? 'No carga ahora mismo.' : 'Este perfil ya no está.') + '</h1><p class="lugar">' + (fallo ? 'Prueba otra vez en un minuto.' : 'Puede que haya cambiado de usuario o que lo haya ocultado. En la app tienes a los demás profesores y caddies.') + '</p></div>' });
  }
  const p = d.perfiles[0], caddie = p.rol === 'caddie';
  let foto = null;
  if (d.foto) {
    try {
      const r = await llamar('/storage/v1/object/sign/avatares/' + d.foto.split('/').map(encodeURIComponent).join('/'), { expiresIn: 86400 });
      if (r.ok) foto = SB + '/storage/v1' + (await r.json()).signedURL;
    } catch (e) { foto = null; }
  }
  const iniciales = d.nombre.split(/\s+/).slice(0, 2).map(x => x[0] || '').join('').toUpperCase();
  const oficio = d.perfiles.length > 1 ? 'Profesor y caddie de golf' : caddie ? 'Caddie de golf' : 'Clases de golf';
  const titulo = d.nombre + ' · ' + oficio + (p.club ? ' en ' + p.club : '');
  const desc = ['Desde ' + euros(Math.min(...d.perfiles.map(x => x.precio))), p.titulo, p.zona].filter(Boolean).join(' · ') + '. Mira sus horas libres y reserva en Banderín.';
  const ld = { '@context': 'https://schema.org', '@type': 'Person', name: d.nombre, jobTitle: oficio, url, ...(p.club ? { workLocation: { '@type': 'Place', name: p.club } } : {}) };
  return pagina({ url, titulo, desc, imagen: origin + '/og.jpg', argumento: url, indexar: true, boton: 'Reservar en la app',
    extra: '<script type="application/ld+json">' + JSON.stringify(ld).replace(/</g, '\\u003c') + '</script>',
    cuerpo: '<div class="cab">' + (foto ? '<img class="foto" src="' + esc(foto) + '" width="112" height="112" alt="Foto de ' + esc(d.nombre) + '">' : '<div class="foto" aria-hidden="true">' + esc(iniciales) + '</div>') +
      '<h1>' + esc(d.nombre) + '</h1><p class="sub">' + esc([oficio, p.titulo].filter(Boolean).join(' · ')) + '</p>' + (p.club ? '<p class="lugar">' + esc(p.club) + '</p>' : '') +
      (d.perfiles.some(x => x.verificado) ? '<span class="sello">✓ Titulación comprobada</span>' : '') + '</div>' + d.perfiles.map(x => bloque(x, d.perfiles.length > 1)).join('') });
}
