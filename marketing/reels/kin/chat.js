const W=(txt,a,k='pop',cls='')=>`<span class="w ${cls}" data-k="${k}" data-at="${a}">${txt}</span>`;
const C={Paco:'#F2B880',Luis:'#9FD3B5',Marta:'#C9B6F2'};
// mensajes: [t, quien ('yo' = propio), texto, escribiendoAntes]
const M=[[-0.3,'Paco','¿Alguien sabe si hay torneo este finde?',0],
 [2.3,'Luis','Mira en la web de la federación',1.0],
 [4.2,'Paco','Hay un PDF de 2019',0.8],
 [6.0,'Marta','En la del club pone «próximamente»',1.0],
 [8.1,'Luis','Del último me enteré el lunes. Ya se había jugado',1.0],
 [10.6,'yo','Mirad',0.9],
 [11.4,'link','',0],
 [13.5,'Paco','¿¿Y esto desde cuándo existe??',0.9],
 [15.6,'Marta','Desde que tú no lees el grupo',1.1],
 [17.1,'Luis','Jajajajaja',0],[17.45,'yo','Jajaja',0],[17.8,'Paco','Vale. Me apunto al del domingo',0]];
const bub=([t,q,tx,ty])=>{
 const typing=ty?`<div class="w" data-k="show" data-at="${(t-ty).toFixed(2)}" data-d="${ty}" style="align-self:${q=='yo'?'flex-end':'flex-start'};background:${q=='yo'?'#F2D27E':'#F4EFE3'};border-radius:30px;padding:22px 30px;display:flex;gap:10px;margin-bottom:-74px;opacity:0"><i style="width:14px;height:14px;border-radius:7px;background:#123323;opacity:.5;display:block"></i><i style="width:14px;height:14px;border-radius:7px;background:#123323;opacity:.5;display:block"></i><i style="width:14px;height:14px;border-radius:7px;background:#123323;opacity:.5;display:block"></i></div>`:'';
 if(q=='link') return `${W(`<div style="background:#F2D27E;border-radius:30px 30px 8px 30px;padding:16px;width:640px;text-align:left;color:#123323">
   <div style="background:#123323;border-radius:20px;padding:30px 30px 26px;color:#F4EFE3"><div style="display:flex;align-items:center;gap:12px;font-weight:700;font-size:34px"><svg width="22" height="34" viewBox="0 0 30 44"><line x1="4" y1="2" x2="4" y2="42" stroke="#F4EFE3" stroke-width="4"/><path d="M6 3 L28 10 L6 18Z" fill="#F2D27E"/></svg>banderín</div>
   <div style="font-family:ISerif;font-size:50px;line-height:1.08;margin-top:14px">Todos los torneos de golf amateur de España</div><div style="font-size:28px;opacity:.75;margin-top:10px">Por fecha, provincia y categoría · gratis</div></div>
   <div style="font-weight:700;font-size:34px;padding:14px 10px 4px">banderin.es</div></div>`,t,'pop')}`.replace('<span class="w ','<span style="align-self:flex-end" class="w ');
 const mine=q=='yo';
 return typing+W(`<div style="max-width:700px;background:${mine?'#F2D27E':'#F4EFE3'};color:#123323;border-radius:${mine?'30px 30px 8px 30px':'30px 30px 30px 8px'};padding:20px 28px;text-align:left;font-size:40px;line-height:1.25">${mine?'':`<div style="font-weight:700;font-size:28px;color:${({Paco:'#B5651D',Luis:'#2E7D57',Marta:'#6A4FB3'})[q]}">${q}</div>`}${tx}</div>`,t,'pop').replace('<span class="w ',`<span style="align-self:${mine?'flex-end':'flex-start'}" class="w `);};
// desplazamiento: cuánto sube la lista en cada momento
const SC=[[8.1,170],[10.6,300],[11.4,700],[13.5,860],[15.6,1000],[17.1,1110],[17.45,1200],[17.8,1300]];
const CFG={dur:20.6,src:'',scenes:[
{t0:0,t1:18.9,still:1,html:`<div class="sans gold" style="position:absolute;top:175px;left:0;right:0;font-size:54px;line-height:1.15">${W('En todo grupo de golf',-0.4,'pop')}<br>${W('hay uno que pregunta esto',-0.3,'pop')}</div>
 <div style="position:absolute;left:80px;right:80px;top:350px;bottom:170px;background:#0e2a1d;border-radius:56px;border:3px solid rgba(244,239,227,.16);overflow:hidden;box-shadow:0 40px 120px rgba(0,0,0,.45)">
  <div style="position:absolute;left:0;right:0;top:0;height:150px;background:#123323;border-bottom:2px solid rgba(244,239,227,.12);display:flex;align-items:center;gap:24px;padding:0 36px;z-index:2">
   <div style="width:84px;height:84px;border-radius:42px;background:#2b6a48;display:flex;align-items:center;justify-content:center"><svg width="30" height="44" viewBox="0 0 30 44"><line x1="4" y1="2" x2="4" y2="42" stroke="#F4EFE3" stroke-width="4"/><path d="M6 3 L28 10 L6 18Z" fill="#F2D27E"/></svg></div>
   <div style="text-align:left"><div style="font-weight:700;font-size:44px">Golf domingos</div><div style="font-size:28px;opacity:.7">Paco, Luis, Marta, tú</div></div></div>
  <div style="position:absolute;left:0;right:0;top:150px;bottom:0;overflow:hidden">
   <div class="w" data-k="scroll" data-at="0" data-steps='${JSON.stringify(SC)}' style="position:absolute;left:30px;right:30px;top:40px;display:flex;flex-direction:column;gap:26px">${M.map(bub).join('')}</div></div></div>`},
{t0:18.9,t1:21,flash:1,html:`<div class="big">${W('Etiqueta',0.05,'slam')}<br>${W('al que siempre',0.3,'pop')}<br>${W('pregunta.',0.5,'pop','gold')}</div><div style="height:70px"></div>${W('<span class="chip" style="font-size:96px;padding:28px 70px">banderin.es</span>',0.85,'slam')}`}]};
CFG.pops=M.map(m=>m[0]); CFG.types=M.filter(m=>m[3]&&m[1]=='yo').map(m=>m[0]-m[3]);
