const W=(txt,a,k='pop',cls='')=>`<span class="w ${cls}" data-k="${k}" data-at="${a}">${txt}</span>`;
const words=(s,t0,step,k='pop',cls='')=>s.split(' ').map((w,i)=>W(w,(t0+i*step).toFixed(2),k,cls)).join(' ');
// «¿Cuántos torneos de enero son para ti?» · embudo en kin · datos de banderin.es a 27/12/2026 (del 4 al 31 de enero, sin cancelados)
// Madrid 18 → sin juveniles ni profesionales 17 → sábado o domingo 11 → sin pitch & putt 5. Cataluña con los mismos filtros: 28.
const CHIP=(t,a)=>W(`<span class="chip" style="font-size:44px;padding:14px 32px;margin:8px">${t}</span>`,a,'pop');
const NUM=(n,a,d)=>`<span class="w" data-k="show" data-at="${a}" data-d="${d}" style="position:absolute;left:0;right:0;top:0;opacity:0">${n}</span>`;
const CFG={dur:23.0,src:'Datos de banderin.es a 27/12/2026 · del 4 al 31 de enero, sin cancelados · fuentes: golfdirecto.com, NextCaddy y federaciones',scenes:[
{t0:0,t1:3.65,html:`<style>.sc{padding:0 250px 0 70px !important}</style><div class="eb">${W('Enero 2027',-0.3)}</div><div class="mid">${W('Quedan',-0.3)}</div>
 <div style="font-family:ISerif;font-size:400px;line-height:.95;color:#F2D27E">${W('257',-0.3,'pop')}</div><div class="sans">${words('torneos de golf',0.2,0.2)}</div>`},
{t0:3.65,t1:5.1,flash:1,html:`<div class="big">${W('¿Cuántos',0.05,'slam')}</div><div class="big gold">${W('son para ti?',0.4,'pop')}</div>`},
{t0:5.1,t1:14.55,still:1,html:`<div class="eb">${W('Tus filtros',0)}</div>
 <div style="display:flex;flex-wrap:wrap;justify-content:center;max-width:760px;min-height:250px;align-content:flex-start">${CHIP('Madrid',0.1)}${CHIP('Sin juveniles ni profesionales',2.2)}${CHIP('Sábado o domingo',5.35)}${CHIP('Sin pitch &amp; putt',7.3)}</div>
 <div style="position:relative;height:400px;width:700px;font-family:ISerif;font-size:400px;line-height:1;color:#F2D27E;margin-top:30px">${NUM(257,0,1.2)}${NUM(18,1.2,2.95)}${NUM(17,4.15,2.45)}${NUM(11,6.6,2.0)}${NUM(5,8.6,1.3)}</div>
 <div class="sans" style="font-size:60px">${W('torneos para ti',0.3)}</div>`},
{t0:14.55,t1:17.3,flash:1,html:`<div class="mid">${W('De',0.0)}</div><div style="font-family:ISerif;font-size:250px;line-height:1;opacity:.55">${W('257',0.1,'pop')}</div><div class="mid">${W('a',1.75)}</div><div style="font-family:ISerif;font-size:360px;line-height:1;color:#F2D27E">${W('5.',1.95,'slam')}</div>`},
{t0:17.3,t1:19.4,html:`<div class="mid">${W('En Cataluña',0.1)}</div><div class="sans" style="margin-top:10px">${W('te salen',0.75)}</div><div style="font-family:ISerif;font-size:400px;line-height:1;color:#F2D27E"><span class="w" data-k="count" data-n="28" data-at="1.0">28</span></div>`},
{t0:19.4,t1:23.1,flash:1,html:`<div class="big gold">${W('¿Y a ti?',0.05,'slam')}</div><div style="height:50px"></div><div class="mid" style="font-size:80px">${words('Haz tu filtro gratis en',0.85,0.14)}</div><div style="height:40px"></div>${W('<span class="chip" style="font-size:96px;padding:28px 70px">banderin.es</span>',2.1,'slam')}`}
]};
