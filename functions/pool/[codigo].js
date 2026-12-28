// Invitación a una Pool: banderin.es/pool/<código>. Con la app instalada se abre dentro; si no, enseña el código.
// No dice de quién es ni quién juega: eso solo lo ve quien entra.
import { pagina } from '../../lib/pagina.js';

export async function onRequestGet({ request, params }) {
  const c = String(params.codigo || '').toUpperCase(), ok = /^[0-9A-F]{8}$/.test(c), origin = new URL(request.url).origin;
  const url = origin + '/pool/' + (ok ? c : '');
  return pagina({ url, titulo: 'Te invitan a una Pool · Banderín', desc: 'La liga de golf con tus amigos: cada vuelta suma y la clasificación se hace sola.', imagen: origin + '/og.jpg',
    argumento: ok ? url : '', estado: ok ? 200 : 404, boton: 'Descargar Banderín',
    cuerpo: ok ? '<div class="cab"><h1>Te invitan a su Pool.</h1><p class="lugar">La liga de golf con tus amigos: cada vuelta suma y la clasificación se hace sola.</p></div>' +
      '<section><h2>Tu código</h2><p class="cod">' + c + '</p><p class="gris">Descarga Banderín, entra en Crear › La Pool y escribe este código.</p></section>'
      : '<div class="cab"><h1>Ese código no es válido.</h1><p class="lugar">Pide a tu amigo que te mande otra vez el enlace de la Pool.</p></div>' });
}
