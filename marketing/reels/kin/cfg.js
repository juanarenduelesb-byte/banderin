const BALL=(i,a)=>`<svg class="w" data-k="pop" data-at="${a}" width="96" height="96" viewBox="-50 -50 100 100" style="margin:6px"><circle r="46" fill="#F4EFE3"/><g fill="#d8d0bd">${[[-18,-14],[0,-22],[18,-14],[-22,6],[0,0],[22,6],[-12,24],[12,24]].map(([x,y])=>`<circle cx="${x}" cy="${y}" r="5"/>`).join('')}</g></svg>`;
const W=(txt,a,k='pop',cls='')=>`<span class="w ${cls}" data-k="${k}" data-at="${a}">${txt}</span>`;
const words=(s,t0,step,k='pop',cls='')=>s.split(' ').map((w,i)=>W(w,(t0+i*step).toFixed(2),k,cls)).join(' ');
const CFG={dur:26.6,src:'Datos de banderin.es a 16/12/2026 · fuentes: golfdirecto.com, NextCaddy y federaciones',scenes:[
{t0:0,t1:2.9,flash:1,html:`<div class="big">${W('Golf',0.05,'slam')} ${W('en',0.45)} ${W('Navidad.',0.6,'pop','gold')}</div>
 <div style="height:60px"></div><div>${W('<span class="chip">Nivel: familia</span>',1.4,'slam')}</div>`},
{t0:2.9,t1:4.8,html:`<div class="eb">${W('Situación 1',0)}</div><div class="big">${W('El cuñado',0.15,'slam','gold')}</div>
 <div class="mid" style="margin-top:30px">${words('que juega una vez al año…',0.6,0.14)}</div>`},
{t0:4.8,t1:6.25,flash:1,html:`<svg class="w" data-k="wig" data-at="0.75" width="360" height="360" viewBox="0 0 200 200"><line x1="60" y1="20" x2="120" y2="160" stroke="#F4EFE3" stroke-width="9" stroke-linecap="round"/><path d="M112 150 Q140 175 175 168 L170 185 Q132 190 104 168Z" fill="#F2D27E"/><rect x="50" y="6" width="22" height="40" rx="8" transform="rotate(-23 61 26)" fill="#123323" stroke="#F4EFE3" stroke-width="4"/></svg>
 <div class="big" style="margin-top:30px">${words('…y te corrige',0.05,0.16)}<br>${W('el swing.',0.75,'slam','gold')}</div>`},
{t0:6.25,t1:8.05,html:`<div class="eb">${W('Situación 2',0)}</div><div class="mid">${words('Te regalan una docena de bolas…',0.08,0.15)}</div>
 <div style="width:720px;display:flex;flex-wrap:wrap;justify-content:center;margin-top:50px">${Array.from({length:12},(_,i)=>BALL(i,(0.75+i*0.06).toFixed(2))).join('')}</div>`},
{t0:8.05,t1:9.7,flash:1,html:`<div class="mid">${words('…que te duran',0.1,0.12)}</div><div style="font-family:ISerif;font-size:520px;line-height:.9;color:#F2D27E">${W('2',0.6,'slam')}</div><div class="sans">${W('hoyos.',0.75,'pop')}</div>`},
{t0:9.7,t1:13.4,html:`<div class="eb">${W('24 de diciembre',0)}</div><div class="big">${W('Nochebuena:',0.05,'slam','gold')}</div>
 <div class="mid" style="margin:24px 0 48px">${words('torneo a 9 hoyos',1.0,0.16)}</div>
 ${W('<div class="card"><b>Torneo Especial Nochebuena 9 Hoyos</b><small>Club de Golf Aranjuez · Madrid · 24/12</small></div>',1.5,'right')}
 <div class="sans gold" style="margin-top:56px">${words('Para llegar a la cena.',2.45,0.15)}</div>`},
{t0:13.4,t1:17.4,flash:1,html:`<div class="eb">${W('1 de enero',0)}</div><div class="big">${W('Año Nuevo:',0.05,'slam')}</div>
 <div style="font-family:ISerif;font-size:400px;line-height:.95;color:#F2D27E"><span class="w" data-k="count" data-n="1" data-at="0.8">1</span></div>
 <div class="sans">${words('torneo en toda España',1.3,0.13)}</div>
 <div style="height:40px"></div>${W('<div class="card"><b>Torneo de Año Nuevo</b><small>La Reserva de Sotogrande · Cádiz · 1/1</small></div>',2.1,'left')}
 <div class="big gold" style="margin-top:40px">${W('Para valientes.',3.15,'slam')}</div>`},
{t0:17.4,t1:20.2,html:`<div class="eb">${W('Reyes',0)}</div><div class="mid">${words('Y en Reyes, uno se llama…',0.1,0.17)}</div>
 <div style="height:70px"></div>${W(`<div style="background:#F4EFE3;color:#123323;border-radius:24px;padding:40px 70px;border:6px dashed #c9a43e;transform:rotate(-4deg)"><div style="font-weight:700;font-size:30px;letter-spacing:.2em">TORNEO DE REYES</div><div style="font-family:ISerif;font-size:150px;line-height:1.05">«El Décimo»</div><div style="font-size:30px;opacity:.7">Fontanals Golf Club · Girona · 3/1</div></div>`,1.75,'slam')}`},
{t0:20.2,t1:21.6,flash:1,html:`<div class="big">${W('Etiqueta',0.03,'slam')}<br>${W('al cuñado.',0.5,'pop','gold')}</div><div style="height:50px"></div>${W('<span class="chip">@cuñado</span>',0.65,'wig')}`},
{t0:21.6,t1:26.7,html:`<div class="mid">${words('Busca tu torneo de fiestas',0.05,0.14)}</div><div style="height:60px"></div>
 ${W('<span class="chip" style="font-size:96px;padding:28px 70px">banderin.es</span>',1.75,'slam')}
 <div class="sans" style="font-size:44px;font-weight:500;margin-top:44px;opacity:.85">${W('Gratis · torneos de golf amateur de España',2.4)}</div>`}
]};
