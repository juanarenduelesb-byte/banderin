const A='#F2D27E',B='#F4EFE3',G='#123323',R='#E0574F',V='#5FBF7F';
const W=(t,a,k='pop',cls='',st='')=>`<span class="w ${cls}" data-k="${k}" data-at="${a}"${st?` style="${st}"`:''}>${t}</span>`;
const BOX=(top,inner,st='')=>`<div style="position:absolute;top:${top}px;left:70px;right:250px;text-align:left;${st}">${inner}</div>`;
const EB=(t,a)=>`<div class="sans" style="font-size:38px;color:${A};letter-spacing:.12em">${W(t,a)}</div>`;
const CTA=(l1,l2,a=0.05)=>BOX(560,`<div class="mid" style="font-size:104px">${W(l1,a)}<br>${W(l2,a+0.3,'pop','gold')}</div><div style="height:70px"></div>${W('<span class="chip" style="font-size:64px">banderin.es</span>',a+0.8,'slam')}`);
// «Los 5 golfistas que te tocan en el tee del 1» · prueba · sin voz
const T=[['El del café','Llega con el café en la mano y sale el primero.'],['El del swing de prácticas','Hace seis antes de cada golpe. Seis.'],['El que lleva la cuenta','Sabe tu resultado mejor que tú.'],['El del palo nuevo','Lo estrena hoy. Y te lo explica hoyo a hoyo.'],['El que encuentra bolas','Vuelve al buggy con seis que no son suyas.']];
const sc=[{t0:0,t1:2.4,noin:1,html:BOX(470,`<div class="big" style="font-size:132px">${W('En todo torneo',-0.3)}<br>${W('te toca',-0.2)} ${W('uno de estos 5.',-0.1,'pop','gold')}</div>`)}];
T.forEach(([n,d],i)=>{const t0=2.4+i*3.3;sc.push({t0,t1:t0+3.3,still:1,flash:1,html:BOX(420,`${EB('TIPO '+(i+1)+' DE 5',0)}<div style="height:30px"></div><div class="card" style="width:760px;padding:56px 52px">${W(`<div style="font-size:200px;font-family:ISerif;line-height:1;color:${A};-webkit-text-stroke:3px ${G}">${i+1}</div>`,0.05,'wig')}<div style="font-family:ISerif;font-size:84px;line-height:1.05;margin-top:24px">${W(n,0.15,'left')}</div><div style="font-size:50px;line-height:1.25;margin-top:30px;font-weight:700">${W(d,0.75,'pop')}</div></div>`)})});
sc.push({t0:18.9,t1:22,flash:1,html:BOX(470,`<div class="mid" style="font-size:112px">${W('¿Cuál eres tú?',0.05)}</div><div style="height:50px"></div><div class="sans" style="font-size:62px">${W('Mándaselo a tu compañero de partida.',0.5,'pop','gold')}</div><div style="height:70px"></div>${W('<span class="chip" style="font-size:56px">banderin.es</span>',1.1,'slam')}`)});
const CFG={dur:21.9,src:'',scenes:sc};CFG.pops=T.map((_,i)=>2.45+i*3.3);

document.getElementById('bg').style.background='radial-gradient(60% 40% at 30% 25%,#1f553a 0%,#123323 50%,#081a12 100%)';document.body.style.background='#081a12';
