// Reel «Traductor del golfista» (3/1). Voz Anselmo.
const A='#F2D27E',B='#F4EFE3',G='#123323';
const W=(t,a,k='pop',cls='',st='')=>`<span class="w ${cls}" data-k="${k}" data-at="${a}"${st?` style="${st}"`:''}>${t}</span>`;
const UI=(dice,sig,aD,aS,n)=>`<div style="position:absolute;top:400px;left:70px;width:760px;text-align:left">
 <div class="sans" style="font-size:36px;color:${A};letter-spacing:.1em;margin-bottom:22px">${W('TRADUCTOR DEL GOLFISTA · '+n+' DE 5',-0.3)}</div>
 <div style="background:${B};color:${G};border-radius:36px 36px 0 0;padding:36px 40px;min-height:300px"><div style="font-size:30px;font-weight:700;opacity:.55;margin-bottom:14px">GOLFISTA</div><div style="font-family:ISerif;font-size:74px;line-height:1.1">${W(dice,aD,'pop')}</div></div>
 <div style="display:flex;justify-content:center;margin:-34px 0;position:relative;z-index:2"><span style="width:68px;height:68px;border-radius:50%;background:${G};border:4px solid ${A};display:grid;place-items:center;color:${A};font-size:38px;font-weight:800">⇅</span></div>
 <div style="background:#1c4a33;border-radius:0 0 36px 36px;padding:46px 40px 36px;min-height:300px"><div style="font-size:30px;font-weight:700;color:${A};opacity:.8;margin-bottom:14px">LO QUE SIGNIFICA</div>
  <div style="position:relative"><span class="w" data-k="show" data-at="${aD+0.5}" data-d="${(aS-aD-0.55).toFixed(2)}" style="display:inline-flex;gap:10px;position:absolute"><i style="width:18px;height:18px;border-radius:50%;background:${A}"></i><i style="width:18px;height:18px;border-radius:50%;background:${A}"></i><i style="width:18px;height:18px;border-radius:50%;background:${A}"></i></span>
  <div class="sans" style="font-size:80px;color:${B}">${W(sig,aS,'slam')}</div></div></div></div>`;
const P=[[1.85,5.7,'«Se ha ido un poco a la derecha.»','Está en otro campo.',1.92,4.24],[5.7,8.85,'«Hoy no estoy fino.»','Pagas tú las cañas.',5.76,7.36],[8.85,12.75,'«Es un hierro 7 suave.»','No llega ni con un 5.',8.88,10.88],[12.75,16.1,'«Ese putt me lo das.»','Mide dos metros.',12.8,14.62],[16.1,20.9,'«Yo juego por divertirme.»','Lleva la cuenta de los golpes de todos.',16.16,18.0]];
const sc=[{t0:0,t1:1.85,noin:1,html:`<div class="eb">${W('Diccionario',-0.3)}</div><div class="big" style="font-size:160px">${W('Traductor',-0.2)}<br>${W('del golfista',0.2,'pop','gold')}</div>`}];
P.forEach(([t0,t1,d,s,aD,aS],i)=>sc.push({t0,t1,still:1,flash:i?1:0,html:UI(d,s,+(aD-t0+0.02).toFixed(2),+(aS-t0).toFixed(2),i+1)}));
sc.push({t0:20.9,t1:24.7,flash:1,html:`<div class="mid" style="font-size:104px">${W('Etiqueta al que',0.05)}<br>${W('dice las cinco.',0.4,'pop','gold')}</div><div style="height:80px"></div><div class="sans" style="font-size:44px;font-weight:600;opacity:.85">${W('Y si quieres jugar de verdad: torneos de toda España en banderin.es',1.2,'fade')}</div>`});
const CFG={dur:24.6,src:'',scenes:sc};
