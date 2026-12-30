const A='#F2D27E',B='#F4EFE3',G='#123323',R='#E0574F',V='#5FBF7F';
const W=(t,a,k='pop',cls='',st='')=>`<span class="w ${cls}" data-k="${k}" data-at="${a}"${st?` style="${st}"`:''}>${t}</span>`;
const BOX=(top,inner,st='')=>`<div style="position:absolute;top:${top}px;left:70px;right:250px;text-align:left;${st}">${inner}</div>`;
const EB=(t,a)=>`<div class="sans" style="font-size:38px;color:${A};letter-spacing:.12em">${W(t,a)}</div>`;
const CTA=(l1,l2,a=0.05)=>BOX(560,`<div class="mid" style="font-size:104px">${W(l1,a)}<br>${W(l2,a+0.3,'pop','gold')}</div><div style="height:70px"></div>${W('<span class="chip" style="font-size:64px">banderin.es</span>',a+0.8,'slam')}`);
// «Un sábado de torneo, hora a hora» · prueba · sin voz
const H=[['06:45','Suena el despertador. Y no te quejas.'],['08:10','Tu hora de salida. Te sudan las manos.'],['10:30','Hoyo 9. Nadie pregunta cómo vas.'],['13:15','Hoyo 19. La mejor parte del día.'],['15:00','Sorteo de regalos. Te toca una toalla.'],['21:00','Ya buscas el torneo del sábado que viene.']];
const sc=[{t0:0,t1:2.4,noin:1,html:BOX(470,`<div class="big" style="font-size:136px">${W('Un sábado',-0.3)}<br>${W('de torneo,',-0.2)}<br>${W('hora a hora.',-0.1,'pop','gold')}</div>`)}];
H.forEach(([h,t],i)=>{const t0=2.4+i*2.9;sc.push({t0,t1:t0+2.9,still:1,html:BOX(440,`<div style="font-family:'IS';font-weight:800;font-size:230px;letter-spacing:-.03em;line-height:1;color:${A}">${W(h,0,'slam')}</div><div style="height:40px;border-bottom:4px solid rgba(244,239,227,.25);width:${Math.round(110+i*130)}px"></div><div style="height:50px"></div><div class="mid" style="font-size:92px">${W(t,0.45,'pop')}</div>`)})});
sc.push({t0:19.8,t1:23,flash:1,html:CTA('El del sábado','que viene, en')});
const CFG={dur:22.9,src:'',scenes:sc};CFG.pops=H.map((_,i)=>2.42+i*2.9);

document.getElementById('bg').style.background='radial-gradient(60% 40% at 30% 25%,#5a4420 0%,#2e2210 50%,#140e06 100%)';document.body.style.background='#140e06';
