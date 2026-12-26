// Reel «Organizar tu golf, antes y ahora»: profes, caddies y torneos. Voz Jaime (ElevenLabs), 23,4 s.
// Zona segura: textos entre y=230 y y=1440 y fuera de los 230 px de la derecha (ganchos.md).
const A='#F2D27E',B='#F4EFE3',G='#123323',R='#E0574F',GR='#2B2F2D';
const W=(txt,a,k='pop',cls='',st='')=>`<span class="w ${cls}" data-k="${k}" data-at="${a}"${st?` style="${st}"`:''}>${txt}</span>`;
const BLK=(txt,a,k='pop',st='')=>W(txt,a,k,'',`display:block;${st}`);
// Antes: fondo gris apagado con etiqueta «ANTES» fija
const GRIS=`<div style="position:absolute;inset:-200px;background:radial-gradient(60% 40% at 40% 30%,#3a3e3b 0%,#242725 60%,#151716 100%);z-index:-1"></div><div class="sans" style="position:absolute;top:250px;left:70px;font-size:34px;letter-spacing:.2em;color:#A9ADA9;background:rgba(255,255,255,.08);padding:10px 22px;border-radius:12px">ANTES</div>`;
const AHORA=`<div class="sans" style="position:absolute;top:250px;left:70px;font-size:34px;letter-spacing:.2em;color:${G};background:${A};padding:10px 22px;border-radius:12px">AHORA</div>`;
const PH=(inner,top=360)=>`<div style="position:absolute;top:${top}px;left:90px;width:720px;height:${1980-top}px;background:#0e2a1d;border-radius:60px 60px 0 0;border:4px solid rgba(244,239,227,.2);border-bottom:0;overflow:hidden;box-shadow:0 40px 120px rgba(0,0,0,.5);text-align:left">
 <div style="height:110px;background:${G};display:flex;align-items:center;gap:16px;padding:0 36px;border-bottom:2px solid rgba(244,239,227,.1)"><svg width="24" height="38" viewBox="0 0 30 44"><line x1="4" y1="2" x2="4" y2="42" stroke="${B}" stroke-width="4"/><path d="M6 3 L28 10 L6 18Z" fill="${A}"/></svg><b style="font-size:36px">Banderín</b><span style="margin-left:auto;font-size:20px;opacity:.55">Pantalla de ejemplo</span></div>
 <div style="position:absolute;left:0;right:0;top:110px;bottom:0">${inner}</div></div>`;
const TOR=(n,c,f,a)=>BLK(`<div style="margin:0 26px 16px;background:${B};color:${G};border-radius:24px;padding:22px 26px"><div style="font-weight:800;font-size:34px">${n}</div><div style="font-size:26px;opacity:.7">${c} · ${f}</div></div>`,a,'left');
const HRS=[['9:00',1],['10:00',0],['16:00',1],['17:00',0,1],['18:00',0],['19:00',1]];
const TABS=Array.from({length:14},(_,i)=>`<div class="w" data-k="drop" data-at="${(0.05+i*0.07).toFixed(2)}" style="position:absolute;left:${70+i*9}px;top:${470+i*46}px;width:640px;height:64px;background:${i%2?'#d9d6cf':'#ecebe6'};border-radius:16px 16px 0 0;color:#333;font-size:26px;font-weight:600;padding:14px 22px;box-sizing:border-box;box-shadow:0 -4px 12px rgba(0,0,0,.25)">${['Club de golf · Torneos','Federación · Calendario','Club · Competiciones 2027','¿Hay torneo el sábado?','Club · Noticias','PDF calendario (3).pdf'][i%6]}</div>`).join('');
const CFG={dur:23.4,src:'',scenes:[
{t0:0,t1:2.25,noin:1,html:`${GRIS}<div class="big" style="font-size:150px;margin-top:-120px">${W('Organizar',-0.3)}<br>${W('tu golf,',-0.2)}<br>${W('antes.',1.2,'slam','','color:#A9ADA9')}</div>`},
{t0:2.25,t1:5.2,still:1,html:`${GRIS}<div style="position:absolute;top:400px;left:0;right:230px;text-align:center">
 <div class="mid" style="font-size:96px">${W('¿Clase?',0.05)}</div>
 <div style="margin:60px auto 0;width:360px;height:360px;border-radius:50%;background:rgba(255,255,255,.07);display:grid;place-items:center" class="w" data-k="ring" data-at="0.9"><svg width="150" height="150" viewBox="0 0 24 24"><path d="M6.6 10.8a15.1 15.1 0 0 0 6.6 6.6l2.2-2.2c.3-.3.7-.4 1-.2 1.1.4 2.3.6 3.6.6.6 0 1 .4 1 1V20c0 .6-.4 1-1 1A17 17 0 0 1 3 4c0-.6.4-1 1-1h3.5c.6 0 1 .4 1 1 0 1.3.2 2.5.6 3.6.1.3 0 .7-.2 1z" fill="${B}"/></svg></div>
 <div class="sans" style="font-size:54px;margin-top:40px">${W('Llamando al club…',0.95,'fade')}</div>
 <div style="margin-top:40px">${W(`<span class="chip" style="background:${R};color:#fff;font-size:64px">Buzón de voz</span>`,2.04,'slam')}</div></div>`},
{t0:5.2,t1:7.5,still:1,flash:1,html:`${GRIS}<div style="position:absolute;top:420px;left:80px;width:770px;display:flex;flex-direction:column;gap:26px">
 <div class="sans" style="font-size:40px;color:#A9ADA9">${W('Profe de golf',0.05,'fade')}</div>
 ${W(`<div style="align-self:flex-end;background:#D7F5C6;color:#1c2a22;font-size:42px;padding:26px 32px;border-radius:34px 34px 8px 34px;max-width:620px">Hola, ¿tendrías hueco para una clase esta semana?<div style="text-align:right;font-size:26px;color:#4fa3e0;margin-top:6px">✓✓ 10:14</div></div>`,0.15,'right','','align-self:flex-end')}
 ${W('<span class="chip" style="background:#4fa3e0;color:#fff;font-size:80px;transform:rotate(-4deg)">EN VISTO</span>',1.5,'slam','','align-self:center;margin-top:60px')}
 ${W('<span class="sans" style="font-size:40px;color:#A9ADA9">desde hace 3 días</span>',1.75,'fade','','align-self:center')}</div>`},
{t0:7.5,t1:10.5,still:1,flash:1,html:`${GRIS}<div class="mid" style="position:absolute;top:330px;left:70px;right:230px;font-size:84px;text-align:left">${W('¿Torneo para el finde?',0.05)}</div>${TABS}
 <div style="position:absolute;top:1180px;left:70px;right:230px;text-align:left">${W(`<span class="chip" style="background:${R};color:#fff;font-size:76px"><span class="w" data-k="count" data-n="40" data-at="1.25">40</span> pestañas</span>`,1.25,'slam')}</div>`},
{t0:10.5,t1:13.0,still:1,flash:1,html:`${GRIS}<div style="position:absolute;top:400px;left:70px;right:230px;text-align:left">
 <div class="big" style="font-size:130px">${W('¿Y caddie?',0.05)}</div>
 <div style="margin-top:70px">${BLK(`<div class="card" style="width:720px;transform:rotate(-2deg)"><b style="font-size:54px">Tu cuñado</b><small style="font-size:34px">Disponible: «si no llueve»</small><small style="font-size:34px">Experiencia: lleva el carro del súper</small></div>`,1.55,'drop')}</div></div>`},
{t0:13.0,t1:14.85,flash:1,html:`${AHORA}<div class="big" style="font-size:190px;margin-top:-80px">${W('Ahora,',0.18,'slam','gold')}</div><div style="height:50px"></div><div class="mid" style="font-size:100px">${W('en Banderín.',1.1,'pop')}</div>`},
{t0:14.85,t1:15.8,still:1,html:`${AHORA}<div class="sans" style="position:absolute;top:330px;left:90px;font-size:58px;color:${A}">${W('Buscas torneo',-0.1,'pop')}</div>${PH(`
 <div style="padding:24px 30px 14px;font-size:28px;opacity:.75">16 torneos · 2 y 3 de enero</div>
 ${TOR('Torneo de Reyes','E. G. Montepríncipe','2 ene',0.05)}${TOR('Torneo Reyes Magos','La Loma Golf','3 ene',0.15)}${TOR("Torneig de Cap d'Any",'Torremirona Golf Club','2 ene',0.25)}
 <div style="padding:6px 30px;font-size:22px;opacity:.6">Fuente: golfdirecto.com</div>`,440)}`},
{t0:15.8,t1:17.4,still:1,html:`${AHORA}<div class="sans" style="position:absolute;top:330px;left:90px;font-size:58px;color:${A}">${W('Pides clase',-0.1,'pop')}</div>${PH(`
 <div style="margin:26px;background:${B};color:${G};border-radius:30px;padding:30px">
  <div style="font-weight:800;font-size:38px">Agenda de Laura · profesora</div><div style="font-size:26px;opacity:.65;margin-top:4px">Martes 5 · clase 1 h · se paga en el campo</div>
  <div style="display:flex;flex-wrap:wrap;gap:16px;margin-top:28px">${HRS.map(([h,oc,sel],i)=>`<span class="w" data-k="pop" data-at="${(0.05+i*0.05).toFixed(2)}" style="position:relative;font-size:36px;font-weight:700;padding:18px 26px;border-radius:22px;${oc?'background:#e5dcc6;opacity:.45;text-decoration:line-through':'background:#fff;border:3px solid #d8cfb8'}">${h}${sel?`<span class="w" data-k="ring" data-at="0.55" style="position:absolute;inset:-5px;border-radius:24px;background:${G};color:${A};display:flex;align-items:center;justify-content:center">${h}</span>`:''}</span>`).join('')}</div>
  ${BLK(`<div style="margin-top:34px;background:${G};color:${A};text-align:center;font-weight:800;font-size:42px;padding:28px;border-radius:26px">Pedir reserva · 17:00</div>`,0.8,'slam')}
 </div>
 <div style="position:absolute;top:16px;left:18px;right:18px;z-index:5">${BLK(`<div style="background:${A};color:${G};border-radius:24px;padding:22px 28px;font-size:32px;box-shadow:0 14px 40px rgba(0,0,0,.45)"><b>Laura</b> ha aceptado tu reserva · 17:00</div>`,1.2,'drop')}</div>`,440)}`},
{t0:17.4,t1:18.6,still:1,html:`${AHORA}<div class="sans" style="position:absolute;top:330px;left:90px;font-size:58px;color:${A}">${W('Reservas caddie',-0.1,'pop')}</div>${PH(`
 ${BLK(`<div style="margin:26px;background:${B};color:${G};border-radius:30px;padding:30px;display:flex;gap:24px;align-items:center"><div style="width:110px;height:110px;border-radius:55px;background:#9FD3B5;display:grid;place-items:center;font-family:ISerif;font-size:58px">D</div><div><div style="font-weight:800;font-size:40px">Daniel · caddie</div><div style="font-size:28px;opacity:.7">Conoce el campo · lee greens</div></div></div>`,0.05,'left')}
 ${BLK(`<div style="margin:0 26px;background:${G};border:3px solid ${A};color:${A};text-align:center;font-weight:800;font-size:42px;padding:28px;border-radius:26px">Reservar para el torneo</div>`,0.45,'slam')}`,440)}`},
{t0:18.6,t1:20.4,flash:1,html:`${AHORA}<div class="big" style="font-size:132px">${W('Sin una',0.05)}<br>${W('sola',0.25)}<br>${W('llamada.',0.62,'slam','gold')}</div>`},
{t0:20.4,t1:23.5,html:`<div class="mid" style="font-size:90px">${W('Torneos, profes',0.05)}<br>${W('y caddies.',0.35,'pop','gold')}</div><div style="height:70px"></div>${W('<span class="chip" style="font-size:62px;padding:22px 50px">Gratis en Banderín</span>',0.9,'slam')}<div class="sans" style="font-size:46px;font-weight:600;margin-top:46px;opacity:.9">${W('banderin.es · App Store',1.3,'fade')}</div>`}
]};
