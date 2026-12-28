// Páginas sueltas de Banderín hechas en el servidor (perfil público de un profesional, invitación a una Pool).
// Mismos colores y letras que site/seo.css. Sin JavaScript: la CSP de site/_headers solo deja scripts propios.
export const APP = 'https://apps.apple.com/es/app/bander%C3%ADn/id6841592290';
export const esc = s => String(s == null ? '' : s).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

const CSS = `*{box-sizing:border-box}body{margin:0;min-height:100vh;background:radial-gradient(120% 60% at 80% 0%,#21533B 0%,#163D2B 40%,#0E2A1E 100%) fixed;color:#F4F1E8;font:16px/1.55 "Public Sans",-apple-system,BlinkMacSystemFont,Arial,sans-serif;-webkit-font-smoothing:antialiased}
main{max-width:560px;margin:0 auto;padding:22px 18px 120px}.logo{font:700 22px/1 "Instrument Sans",sans-serif;letter-spacing:-.03em;color:#FAF7EE;text-decoration:none;display:inline-block;padding:10px 0}
.cab{text-align:center;padding:22px 0 20px}.foto{width:112px;height:112px;border-radius:50%;border:3px solid #E9C77E;object-fit:cover;display:grid;place-items:center;margin:0 auto 14px;background:#1C4734;font:700 36px/1 "Public Sans",sans-serif;color:#E9C77E}
h1{font:400 38px/1.08 "Libre Caslon Display",Georgia,serif;margin:0 0 6px;text-wrap:balance}.sub{color:#E9C77E;font-weight:600;margin:0}.lugar{color:#BFCDC4;margin:4px 0 0}.sello{display:inline-block;margin-top:12px;background:#E9C77E;color:#13201A;border-radius:99px;padding:6px 14px;font-weight:700;font-size:14px}
section{background:#FAF7EE;color:#13201A;border-radius:22px;padding:20px;margin:0 0 14px}h2{font:700 18px/1.2 "Public Sans",sans-serif;margin:0 0 10px}p{margin:0 0 10px}section p:last-child{margin:0}
ul{list-style:none;margin:0;padding:0}li{display:flex;justify-content:space-between;gap:14px;padding:11px 0;border-top:1px solid #E4DDCB}li:first-child{border:0;padding-top:0}li:last-child{padding-bottom:0}li b{white-space:nowrap;font-variant-numeric:tabular-nums}li small{display:block;color:#55645B;font-size:14px}
.chips{display:flex;flex-wrap:wrap;gap:7px;margin-top:12px}.chips span{background:#E3EADF;color:#1C4734;border-radius:99px;padding:5px 12px;font-size:14px;font-weight:600}.gris{color:#55645B}
.pie{position:fixed;left:0;right:0;bottom:0;padding:12px 18px calc(14px + env(safe-area-inset-bottom));background:linear-gradient(#0E2A1E00,#0E2A1E 32%)}.bot{display:block;max-width:524px;margin:0 auto;text-align:center;background:#E9C77E;color:#13201A;text-decoration:none;font-weight:700;font-size:17px;border-radius:16px;padding:17px}.bot:focus-visible,.logo:focus-visible{outline:3px solid #fff;outline-offset:3px}
.cod{font:700 34px/1 "Public Sans",monospace;letter-spacing:.14em;text-align:center;padding:12px 0}`;

export function pagina({ url, titulo, desc, imagen, argumento, indexar, cuerpo, boton, estado = 200, extra = '', cache = 300 }) {
  const cab = '<!DOCTYPE html><html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">' +
    '<title>' + esc(titulo) + '</title><meta name="description" content="' + esc(desc) + '">' + (indexar ? '' : '<meta name="robots" content="noindex">') +
    '<meta name="theme-color" content="#163D2B"><link rel="icon" href="/icons/icon.svg"><link rel="apple-touch-icon" href="/icons/apple-touch-icon.png">' +
    '<meta name="apple-itunes-app" content="app-id=6841592290' + (argumento ? ', app-argument=' + esc(argumento) : '') + '">' +
    '<meta property="og:type" content="profile"><meta property="og:site_name" content="Banderín"><meta property="og:title" content="' + esc(titulo) + '">' +
    '<meta property="og:description" content="' + esc(desc) + '"><meta property="og:url" content="' + esc(url) + '"><meta property="og:image" content="' + esc(imagen) + '">' +
    '<meta name="twitter:card" content="summary_large_image"><link rel="canonical" href="' + esc(url) + '">' + extra +
    '<style>@font-face{font-family:"Public Sans";font-weight:400;font-display:swap;src:url(/fonts/public-sans-latin-400-normal.woff2) format("woff2")}@font-face{font-family:"Public Sans";font-weight:600;font-display:swap;src:url(/fonts/public-sans-latin-600-normal.woff2) format("woff2")}@font-face{font-family:"Public Sans";font-weight:700;font-display:swap;src:url(/fonts/public-sans-latin-700-normal.woff2) format("woff2")}@font-face{font-family:"Libre Caslon Display";font-display:swap;src:url(/fonts/libre-caslon-display-latin-400-normal.woff2) format("woff2")}@font-face{font-family:"Instrument Sans";font-weight:700;font-display:swap;src:url(/fonts/instrument-sans-latin-700-normal.woff2) format("woff2")}' + CSS + '</style></head>';
  return new Response(cab + '<body><main><a class="logo" href="/">banderín</a>' + cuerpo + '</main><div class="pie"><a class="bot" href="' + APP + '">' + esc(boton) + '</a></div></body></html>',
    { status: estado, headers: { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'public, max-age=' + cache } });
}
