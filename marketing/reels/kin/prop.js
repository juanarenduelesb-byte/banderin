const W=(txt,a,k='pop',cls='')=>`<span class="w ${cls}" data-k="${k}" data-at="${a}">${txt}</span>`;
const words=(s,t0,step,k='pop',cls='')=>s.split(' ').map((w,i)=>W(w,(t0+i*step).toFixed(2),k,cls)).join(' ');
const CLUB=`<svg width="300" height="300" viewBox="0 0 200 200"><line x1="60" y1="20" x2="120" y2="160" stroke="#F4EFE3" stroke-width="9" stroke-linecap="round"/><path d="M112 150 Q140 175 175 168 L170 185 Q132 190 104 168Z" fill="#F2D27E"/><rect x="50" y="6" width="22" height="40" rx="8" transform="rotate(-23 61 26)" fill="#123323" stroke="#F4EFE3" stroke-width="4"/></svg>`;
const CFG={dur:26.8,src:'Datos de banderin.es a 20/12/2026 · fuentes: golfdirecto.com, NextCaddy y federaciones',scenes:[
{t0:0,t1:2.75,flash:1,html:`<div class="big">${W('Propósitos',0.05,'slam')}</div><div class="mid" style="margin-top:20px">${W('de golf para',0.7)}</div>
 <div style="font-family:ISerif;font-size:330px;line-height:1;color:#F2D27E;margin-top:20px"><span class="w" data-k="count" data-n="2027" data-at="1.2">2027</span></div>`},
{t0:2.75,t1:4.65,html:`<div class="eb">${W('Propósito 1',0)}</div><div class="big">${W('Entrenar',0.1,'slam')}<br>${W('el putt.',0.45,'pop','gold')}</div>
 <svg class="w" data-k="pop" data-at="0.9" width="700" height="160" viewBox="0 0 700 160" style="margin-top:60px"><line x1="40" y1="110" x2="660" y2="110" stroke="#F4EFE3" stroke-width="3" opacity=".3"/><ellipse cx="600" cy="112" rx="46" ry="14" fill="#081a12"/><circle class="w" data-k="left" data-at="1.0" cx="585" cy="96" r="16" fill="#F4EFE3"/></svg>`},
{t0:4.65,t1:6.6,flash:1,html:`<div class="mid">${W('Como en…',0.05)}</div><div style="height:30px"></div>
 <div style="font-family:ISerif;font-size:150px;line-height:1.05;opacity:.35">${W('2024',0.45)}</div>
 <div style="font-family:ISerif;font-size:150px;line-height:1.05;opacity:.6">${W('2025',0.75)}</div>
 <div style="font-family:ISerif;font-size:220px;line-height:1.05;color:#F2D27E">${W('2026.',1.05,'slam')}</div>`},
{t0:6.6,t1:8.65,html:`<div class="eb">${W('Propósito 2',0)}</div><div class="big">${W('Bajar',0.1,'slam')}<br>${W('el hándicap.',0.6,'pop','gold')}</div>
 <svg class="w" data-k="drop" data-at="0.9" width="160" height="200" viewBox="0 0 160 200" style="margin-top:50px"><path d="M80 10 V170 M20 115 L80 180 L140 115" fill="none" stroke="#F2D27E" stroke-width="16" stroke-linecap="round" stroke-linejoin="round"/></svg>`},
{t0:8.65,t1:9.8,flash:1,html:`<div class="big">${W('Esta vez',0.05,'pop')}</div><div style="font-family:ISerif;font-size:380px;line-height:1;color:#F2D27E">${W('sí.',0.35,'slam')}</div>`},
{t0:9.8,t1:12.5,html:`<div class="eb">${W('Propósito 3',0)}</div><div class="big">${W('No comprarte',0.15,'slam')}<br>${W('otro driver.',1.2,'pop','gold')}</div>
 <div style="margin-top:40px">${W(CLUB,1.5,'wig')}</div>`},
{t0:12.5,t1:14.03,flash:1,html:`<div class="mid">${W('Hasta las',0.05)}</div><div style="font-family:ISerif;font-size:250px;line-height:1;color:#F2D27E">${W('rebajas.',0.35,'slam')}</div>`},
{t0:14.03,t1:16.2,html:`<div class="eb">${W('Propósito 4',0)}</div><div class="big">${W('Jugar más',0.1,'slam')}<br>${W('torneos.',0.75,'pop','gold')}</div>`},
{t0:16.2,t1:19.4,flash:1,html:`<div class="mid">${words('Este es fácil:',0.05,0.18)}</div><div class="sans" style="margin-top:40px">${W('en enero ya hay',0.95)}</div>
 <div style="font-family:ISerif;font-size:330px;line-height:1;color:#F2D27E">${W('+',1.6,'pop')}<span class="w" data-k="count" data-n="240" data-at="1.6">240</span></div>
 <div class="sans" style="font-size:64px">${W('torneos publicados',2.2)}</div>
 <div style="font-size:40px;opacity:.8;margin-top:24px">${W('en 14 comunidades · datos a 20/12',2.5)}</div>`},
{t0:19.4,t1:22.45,html:`<div class="big">${W('Etiqueta',0.03,'slam')}</div><div class="mid" style="margin-top:20px">${words('al que lleva',0.4,0.15)}</div>
 <div style="font-family:ISerif;font-size:200px;line-height:1.05;color:#F2D27E">${W('10 años',1.0,'slam')}</div>
 <div class="mid" style="font-size:92px">${words('con el mismo propósito.',1.6,0.16)}</div>`},
{t0:22.45,t1:26.9,html:`<div class="mid">${words('Los torneos de enero',0.05,0.14)}</div><div style="height:60px"></div>
 ${W('<span class="chip" style="font-size:96px;padding:28px 70px">banderin.es</span>',1.9,'slam')}
 <div class="sans" style="font-size:44px;font-weight:500;margin-top:44px;opacity:.85">${W('Gratis · torneos de golf amateur de España',2.4)}</div>`}
]};
