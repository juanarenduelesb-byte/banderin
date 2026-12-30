const A='#F2D27E',B='#F4EFE3',G='#123323',R='#E0574F',V='#5FBF7F';
const W=(t,a,k='pop',cls='',st='')=>`<span class="w ${cls}" data-k="${k}" data-at="${a}"${st?` style="${st}"`:''}>${t}</span>`;
const BOX=(top,inner,st='')=>`<div style="position:absolute;top:${top}px;left:70px;right:250px;text-align:left;${st}">${inner}</div>`;
const EB=(t,a)=>`<div class="sans" style="font-size:38px;color:${A};letter-spacing:.12em">${W(t,a)}</div>`;
const CTA=(l1,l2,a=0.05)=>BOX(560,`<div class="mid" style="font-size:104px">${W(l1,a)}<br>${W(l2,a+0.3,'pop','gold')}</div><div style="height:70px"></div>${W('<span class="chip" style="font-size:64px">banderin.es</span>',a+0.8,'slam')}`);
// «Excusas de golfista, hoyo a hoyo» · prueba · sin voz
const X=[[1,'+1','Todavía estoy frío.'],[4,'+5','Estos greens no los han cortado.'],[9,'+11','Es que he desayunado poco.'],[13,'+16','El viento ha cambiado justo ahora.'],[16,'+21','Este campo no es para mi juego.'],[18,'+24','El año que viene, este torneo lo gano.']];
const dots=h=>`<div style="display:flex;gap:6px;margin-top:20px">${Array.from({length:18},(_,i)=>`<i style="width:34px;height:34px;border-radius:50%;background:${i<h?A:'rgba(244,239,227,.18)'}"></i>`).join('')}</div>`;
const sc=[{t0:0,t1:2.4,noin:1,html:BOX(470,`<div class="big" style="font-size:140px">${W('Excusas',-0.3)}<br>${W('de golfista,',-0.2)}<br>${W('hoyo a hoyo.',-0.1,'pop','gold')}</div>`)}];
X.forEach(([h,s,e],i)=>{const t0=2.4+i*2.9;sc.push({t0,t1:t0+2.9,still:1,html:BOX(400,`<div style="display:flex;justify-content:space-between;align-items:flex-end"><div><div class="sans" style="font-size:40px;color:${A};letter-spacing:.12em">HOYO</div><div style="font-family:ISerif;font-size:230px;line-height:.9">${W(String(h),0,'slam')}</div></div><div>${W(`<span class="chip" style="font-size:70px;background:${R};color:#fff">${s}</span>`,0.35,'wig')}</div></div>${dots(h)}<div style="height:70px"></div><div class="mid" style="font-size:96px">${W('«'+e+'»',0.55,'pop')}</div>`)})});
sc.push({t0:19.8,t1:23,flash:1,html:BOX(470,`<div class="mid" style="font-size:112px">${W('¿Cuál es',0.05)}<br>${W('la tuya?',0.3,'pop','gold')}</div><div style="height:60px"></div><div class="sans" style="font-size:56px">${W('El próximo torneo, en',0.8,'pop')}</div><div style="height:30px"></div>${W('<span class="chip" style="font-size:56px">banderin.es</span>',1.2,'slam')}`)});
const CFG={dur:22.9,src:'',scenes:sc};CFG.pops=X.map((_,i)=>2.42+i*2.9);

document.getElementById('bg').style.background='radial-gradient(60% 40% at 30% 25%,#5a2a22 0%,#2e1512 50%,#140806 100%)';document.body.style.background='#140806';
