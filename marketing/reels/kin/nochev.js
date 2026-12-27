const W=(txt,a,k='pop',cls='')=>`<span class="w ${cls}" data-k="${k}" data-at="${a}">${txt}</span>`;
const words=(s,t0,step,k='pop',cls='')=>s.split(' ').map((w,i)=>W(w,(t0+i*step).toFixed(2),k,cls)).join(' ');
// Nochevieja en el grupo de golf · estilo 3 (chat del grupo) · datos de banderin.es a 27/12/2026
// mensajes: [t, quien ('yo' = propio), texto, escribiendoAntes]; tiempos sacados de la voz (chat_build.py)
const M=[[2.24, "Paco", "¿Alguien juega el 31?", 0], [3.8, "Luis", "¿El 31? Tengo cena con mi suegra", 0], [6.64, "Marta", "Hay uno que se llama «Torneo Última Oportunidad»", 0], [9.8, "Paco", "Hecho para ti, Luis", 0], [10.93, "Luis", "¿Y el 1 de enero? Ese día no juega nadie", 0], [13.96, "yo", "Hay dos. Uno es a 9 hoyos, con 3 palos y el putter", 0.45], [18.88, "Marta", "Con la resaca, 3 palos me sobran", 0], [21.61, "yo", "Están todos aquí", 0.45], [22.89, "link", "", 0], [23.34, "Paco", "Me apunto al de Última Oportunidad", 0]];
const NC={Paco:'#B5651D',Luis:'#2E7D57',Marta:'#6A4FB3'};
const bub=([t,q,tx,ty])=>{
 const typing=ty?`<div class="w" data-k="show" data-at="${(t-ty).toFixed(2)}" data-d="${ty}" style="align-self:${q=='yo'?'flex-end':'flex-start'};background:${q=='yo'?'#F2D27E':'#F4EFE3'};border-radius:30px;padding:20px 28px;display:flex;gap:10px;margin-bottom:-70px;opacity:0"><i style="width:13px;height:13px;border-radius:7px;background:#123323;opacity:.5;display:block"></i><i style="width:13px;height:13px;border-radius:7px;background:#123323;opacity:.5;display:block"></i><i style="width:13px;height:13px;border-radius:7px;background:#123323;opacity:.5;display:block"></i></div>`:'';
 if(q=='link') return W(`<div style="background:#F2D27E;border-radius:28px 28px 8px 28px;padding:14px;width:540px;text-align:left;color:#123323">
   <div style="background:#123323;border-radius:18px;padding:24px 26px 22px;color:#F4EFE3"><div style="display:flex;align-items:center;gap:12px;font-weight:700;font-size:30px"><svg width="20" height="30" viewBox="0 0 30 44"><line x1="4" y1="2" x2="4" y2="42" stroke="#F4EFE3" stroke-width="4"/><path d="M6 3 L28 10 L6 18Z" fill="#F2D27E"/></svg>banderín</div>
   <div style="font-family:ISerif;font-size:42px;line-height:1.08;margin-top:12px">Torneos de golf del 31/12, 1/1 y Reyes</div><div style="font-size:25px;opacity:.75;margin-top:8px">Por fecha y provincia · gratis</div></div>
   <div style="font-weight:700;font-size:30px;padding:12px 8px 2px">banderin.es</div></div>`,t,'pop').replace('<span class="w ','<span style="align-self:flex-end" class="w ');
 const mine=q=='yo';
 return typing+W(`<div style="max-width:560px;background:${mine?'#F2D27E':'#F4EFE3'};color:#123323;border-radius:${mine?'28px 28px 8px 28px':'28px 28px 28px 8px'};padding:18px 26px;text-align:left;font-size:37px;line-height:1.24">${mine?'':`<div style="font-weight:700;font-size:26px;color:${NC[q]}">${q}</div>`}${tx}</div>`,t,'pop').replace('<span class="w ',`<span style="align-self:${mine?'flex-end':'flex-start'}" class="w `);};
// desplazamiento estimado: alto de cada burbuja (≈23 caracteres por línea)
const VIS=800; let acc=0; const SCR=[];
M.forEach(([t,q,tx])=>{const h=q=='link'?330:(q=='yo'?0:34)+Math.ceil(tx.length/23)*46+36; acc+=h+24; if(acc>VIS) SCR.push([+(t).toFixed(2),acc-VIS]);});
const CT=25.77;
const CFG={dur:30.7,src:'Datos de banderin.es a 27/12/2026 · fuentes: golfdirecto.com, NextCaddy y federaciones',scenes:[
{t0:0,t1:CT-0.05,still:1,html:`<div class="sans gold" style="position:absolute;top:240px;left:70px;right:250px;font-size:62px;line-height:1.1">${W('Nochevieja',-0.3,'pop')} ${W('en el grupo',-0.3,'pop')}<br>${W('de golf',-0.3,'pop')}</div>
 <div style="position:absolute;left:70px;right:250px;top:420px;bottom:480px;background:#0e2a1d;border-radius:52px;border:3px solid rgba(244,239,227,.16);overflow:hidden;box-shadow:0 40px 120px rgba(0,0,0,.45)">
  <div style="position:absolute;left:0;right:0;top:0;height:130px;background:#123323;border-bottom:2px solid rgba(244,239,227,.12);display:flex;align-items:center;gap:22px;padding:0 30px;z-index:2">
   <div style="width:76px;height:76px;border-radius:38px;background:#2b6a48;display:flex;align-items:center;justify-content:center"><svg width="28" height="40" viewBox="0 0 30 44"><line x1="4" y1="2" x2="4" y2="42" stroke="#F4EFE3" stroke-width="4"/><path d="M6 3 L28 10 L6 18Z" fill="#F2D27E"/></svg></div>
   <div style="text-align:left"><div style="font-weight:700;font-size:40px">Golf domingos</div><div style="font-size:26px;opacity:.7">Paco, Luis, Marta, tú</div></div></div>
  <div style="position:absolute;left:0;right:0;top:130px;bottom:0;overflow:hidden">
   <div class="w" data-k="scroll" data-at="0" data-steps='${JSON.stringify(SCR)}' style="position:absolute;left:26px;right:26px;top:34px;display:flex;flex-direction:column;gap:24px">${M.map(bub).join('')}</div></div></div>`},
{t0:CT-0.05,t1:30.9,flash:1,html:`<style>.sc{padding:0 250px 0 70px !important}</style><div class="mid">${words('El 31 hay',0.05,0.2)}</div>
 <div style="font-family:ISerif;font-size:400px;line-height:.95;color:#F2D27E"><span class="w" data-k="count" data-n="13" data-at="0.9">13</span></div>
 <div class="sans" style="font-size:80px">${words('torneos de golf en España',1.3,0.15)}</div>
 <div class="big gold" style="margin-top:40px">${W('¿Tú juegas?',3.1,'slam')}</div>
 <div style="height:50px"></div>${W('<span class="chip" style="font-size:84px;padding:24px 60px">banderin.es</span>',3.6,'slam')}`}]};
CFG.pops=M.map(m=>m[0]);
