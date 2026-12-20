const W=(txt,a,k='pop',cls='')=>`<span class="w ${cls}" data-k="${k}" data-at="${a}">${txt}</span>`;
const words=(s,t0,step,k='pop',cls='')=>s.split(' ').map((w,i)=>W(w,(t0+i*step).toFixed(2),k,cls)).join(' ');
const FLAG=`<svg width="30" height="44" viewBox="0 0 30 44"><line x1="4" y1="2" x2="4" y2="42" stroke="#F4EFE3" stroke-width="4"/><path d="M6 3 L28 10 L6 18Z" fill="#F2D27E"/></svg>`;
const PHONE=(title,sub,inner,bot=200)=>`<div style="position:absolute;left:80px;right:80px;top:330px;bottom:${bot}px;background:#0e2a1d;border-radius:56px;border:3px solid rgba(244,239,227,.16);overflow:hidden;box-shadow:0 40px 120px rgba(0,0,0,.45)">
 <div style="position:absolute;left:0;right:0;top:0;height:150px;background:#123323;border-bottom:2px solid rgba(244,239,227,.12);display:flex;align-items:center;gap:24px;padding:0 36px">
 <div style="width:84px;height:84px;border-radius:42px;background:#2b6a48;display:flex;align-items:center;justify-content:center">${FLAG}</div>
 <div style="text-align:left"><div style="font-weight:700;font-size:44px">${title}</div><div style="font-size:28px;opacity:.7">${sub}</div></div></div>
 <div style="position:absolute;left:40px;right:40px;top:190px;bottom:40px;display:flex;flex-direction:column;gap:22px;align-items:stretch">${inner}</div></div>`;
const B=(q,tx,a,mine)=>W(`<div style="max-width:680px;background:${mine?'#F2D27E':'#F4EFE3'};color:#123323;border-radius:${mine?'30px 30px 8px 30px':'30px 30px 30px 8px'};padding:20px 28px;text-align:left;font-size:42px;line-height:1.25">${q?`<div style="font-weight:700;font-size:28px;color:#B5651D">${q}</div>`:''}${tx}</div>`,a,'pop').replace('<span class="w ',`<span style="align-self:${mine?'flex-end':'flex-start'}" class="w `);
const SEEN=(n,a)=>W(`<div style="font-size:32px;opacity:.65;text-align:right">Visto por ${n}</div>`,a,'pop').replace('<span class="w ','<span style="align-self:flex-end" class="w ');
const FIELD=(l,v,a)=>W(`<div style="background:#F4EFE3;color:#123323;border-radius:26px;padding:22px 30px;text-align:left;width:840px"><div style="font-size:28px;opacity:.6;font-weight:700">${l}</div><div style="font-size:50px;font-weight:700">${v}</div></div>`,a,'left');
const REQ=(n,h,a,ok)=>W(`<div style="background:#F4EFE3;color:#123323;border-radius:30px;padding:26px 30px;text-align:left;width:840px;display:flex;align-items:center;gap:22px">
 <div style="width:86px;height:86px;border-radius:43px;background:#2b6a48;color:#F4EFE3;font-weight:800;font-size:40px;display:flex;align-items:center;justify-content:center">${n[0]}</div>
 <div style="flex:1"><div style="font-size:42px;font-weight:800">${n} quiere unirse</div><div style="font-size:30px;opacity:.65">Hándicap ${h}</div></div>
 <div style="position:relative;width:220px;height:76px">
  <div style="position:absolute;inset:0;background:#123323;color:#F4EFE3;border-radius:40px;font-weight:800;font-size:32px;display:flex;align-items:center;justify-content:center">Aceptar</div>
  <span class="w" data-k="slam" data-at="${ok}" style="position:absolute;inset:0"><div style="width:220px;height:76px;background:#F2D27E;color:#123323;border-radius:40px;font-weight:800;font-size:32px;display:flex;align-items:center;justify-content:center">Aceptado</div></span></div></div>`,a,'right');
const CAP=(html)=>`<div class="sans gold" style="position:absolute;top:165px;left:0;right:0;font-size:58px;line-height:1.15">${html}</div>`;
const CFG={dur:31.0,src:'Escena recreada: nombres, campo y hándicaps inventados',scenes:[
{t0:0,t1:9.08,still:1,html:`${CAP(W('¿El domingo os faltan dos?',0,'slam'))}${PHONE('Golf domingos','Paco, Luis, Marta, Andrés, tú',
 B('','¿Quién se apunta el domingo a las 9? Nos faltan dos',2.05,1)+SEEN('Luis',3.5)+SEEN('Marta',4.2)+SEEN('Andrés',5.0)+B('Paco','Yo no puedo, comida familiar',6.3,0),520)}`},
{t0:9.08,t1:15.6,still:1,html:`${CAP(W('Así que publicas la partida',0.05,'pop'))}${PHONE('Nueva partida','Banderín Social',
 FIELD('Campo','El de siempre',1.95)+FIELD('Día y hora','Domingo · 9:00',2.45)+FIELD('Plazas libres','2',3.55)+FIELD('Hándicap que buscas','De 10 a 28',4.5)+
 W('<div style="background:#F2D27E;color:#123323;border-radius:40px;padding:24px;font-weight:800;font-size:46px;width:840px">Publicar partida</div>',5.6,'slam'))}`},
{t0:15.6,t1:20.12,still:1,html:`${CAP(W('Tú decides',2.6,'slam'))}${PHONE('Solicitudes','Domingo · 9:00 · 2 plazas',
 REQ('Lucía','17,4',0.05,3.55)+REQ('Pablo','22,1',1.4,3.75),640)}`},
{t0:20.12,t1:23.66,still:1,html:`${CAP(W('El chat de la partida',0.05,'pop'))}${PHONE('Domingo · 9:00','4 jugadores',
 B('Lucía','¿Salimos de amarillas?',1.45,0)+B('','Hecho',2.75,1),640)}`},
{t0:23.66,t1:26.42,flash:1,html:`<div class="eb">${W('Domingo, 9:00',0)}</div><div class="big">${W('Cuatro',1.6,'slam')}<br>${W('en el tee.',1.95,'pop','gold')}</div>
 <svg width="760" height="220" viewBox="0 0 760 220" style="margin-top:60px">${[0,1,2,3].map(i=>`<g class="w" data-k="drop" data-at="${(0.3+i*0.3).toFixed(2)}"><rect x="${85+i*190}" y="150" width="14" height="50" fill="#F4EFE3" opacity=".6"/><circle cx="${92+i*190}" cy="128" r="26" fill="#F4EFE3"/></g>`).join('')}</svg>`},
{t0:26.42,t1:31.1,html:`<div class="mid">${words('Publica tu partida gratis',0.05,0.16)}</div><div style="height:60px"></div>
 ${W('<span class="chip" style="font-size:96px;padding:28px 70px">banderin.es</span>',2.15,'slam')}
 <div class="sans" style="font-size:44px;font-weight:500;margin-top:44px;opacity:.85">${W('App de Banderín · Banderín Social',2.6)}</div>`}
]};
