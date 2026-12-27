const W=(txt,a,k='pop',cls='')=>`<span class="w ${cls}" data-k="${k}" data-at="${a}">${txt}</span>`;
const words=(s,t0,step,k='pop',cls='')=>s.split(' ').map((w,i)=>W(w,(t0+i*step).toFixed(2),k,cls)).join(' ');
const CARD=(t,s,a,r)=>W(`<div class="card" style="width:680px;transform:rotate(${r}deg);margin:14px 0"><b>${t}</b><small>${s}</small></div>`,a,r<0?'left':'right');
// «Primer golf del año. Nivel: turrón» · estilo 2 (tipográfico) · segunda parte de «Golf en Navidad. Nivel: familia»
// Gancho b (pruebas D-023: a = fórmula 21 humor, b = 23 estadística, c = 3 nadie te lo cuenta). Datos de banderin.es a 27/12/2026.
const SH=0.9;
const S=[
{t0:0,t1:4.2,html:`<style>.sc{padding:0 250px 0 70px !important}</style><div class="eb">${W('Del 2 al 6 de enero',-0.3,'pop')}</div><div class="mid">${W('hay',-0.3,'pop')}</div><div style="font-family:ISerif;font-size:420px;line-height:.95;color:#F2D27E">${W('36',-0.3,'pop')}</div><div class="sans">${W('torneos de golf',-0.2,'pop')}</div>`},
{t0:4.2,t1:5.9,html:`<div class="eb">${W('Primer golf del año',0)}</div><div style="font-family:ISerif;font-size:330px;line-height:1;color:#F2D27E"><span class="w" data-k="count" data-n="14" data-at="0.1">14</span></div><div class="sans">${W('días sin tocar',0.5)}<br>${W('un palo.',0.95,'slam')}</div>`},
{t0:5.9,t1:7.8,flash:1,html:`<div class="big">${W('El swing,',0.05,'slam')}</div><div style="font-family:ISerif;font-size:230px;line-height:1;color:#F2D27E">${W('oxidado.',0.85,'wig')}</div>`},
{t0:7.8,t1:11.2,html:`<div class="mid">${words('La docena de bolas',0.1,0.15)}</div><div class="sans" style="font-size:64px;margin-top:20px">${W('que te regalaron',1.0)}</div>
 <div style="font-family:ISerif;font-size:300px;line-height:1;color:#F2D27E;margin-top:20px">${W('12',1.5,'pop')}<span style="font-size:180px"> ${W('→ 0',2.1,'slam')}</span></div>
 <div class="sans" style="font-size:72px">${W('en 3 hoyos.',2.4,'slam')}</div>`},
{t0:11.2,t1:14.5,flash:1,html:`<div class="eb">${W('Propósito de 2027',0)}</div><div style="position:relative"><div class="big">${W('Entrenar',0.2,'slam')}<br>${W('el putt.',0.8,'pop','gold')}</div>
 <div style="position:absolute;left:-30px;right:-30px;top:44%;transform:rotate(-5deg)"><div class="w" data-k="strike" data-at="1.95" style="height:46px;background:#B5534A;width:var(--w)"></div></div></div>
 <div class="sans" style="font-size:72px;margin-top:60px">${W('Roto el día 2.',2.0,'slam')}</div>`},
{t0:14.5,t1:17.15,html:`<div class="mid">${W('Pero los torneos',0.1)}</div><div class="big gold">${W('de Reyes',0.9,'slam')}</div><div class="mid" style="margin-top:20px">${W('existen',1.6)} ${W('de verdad.',1.9)}</div>`},
{t0:17.15,t1:21.05,still:1,html:`<div class="eb">${W('Torneos reales',0)}</div>${CARD('Torneo de Reyes «El Décimo»','Fontanals Golf Club · Girona · 3 de enero',0.2,-2)}<div style="height:40px"></div>${CARD('Torneo 9 hoyos Especial Reyes «3 Palos»','Club de Golf Aranjuez · Madrid · 6 de enero',2.1,2)}`},
{t0:21.05,t1:24.85,flash:1,html:`<div class="eb">${W('Del 2 al 6 de enero',0.05)}</div><div style="font-family:ISerif;font-size:420px;line-height:.95;color:#F2D27E"><span class="w" data-k="count" data-n="36" data-at="1.8">36</span></div><div class="sans">${words('torneos en España',2.5,0.18)}</div>`},
{t0:24.85,t1:26.8,html:`<div class="mid">${W('Búscalo en',0.1)}</div><div style="height:50px"></div>${W('<span class="chip" style="font-size:96px;padding:28px 70px">banderin.es</span>',0.7,'slam')}`},
{t0:26.8,t1:30.0,flash:1,html:`<div class="mid">${W('Y el',0.05)}</div><div style="font-family:ISerif;font-size:250px;line-height:1;color:#F2D27E">${W('turrón,',0.3,'slam')}</div><div class="sans" style="font-size:72px;margin-top:30px">${words('para después del',1.1,0.15)}</div><div class="big">${W('hoyo 18.',1.65,'slam')}</div>`}
];
const CFG={dur:30.0,src:'Datos de banderin.es a 27/12/2026 · fuentes: golfdirecto.com, NextCaddy y federaciones',scenes:S};
