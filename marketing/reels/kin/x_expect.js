const A='#F2D27E',B='#F4EFE3',G='#123323',R='#E0574F',V='#5FBF7F';
const W=(t,a,k='pop',cls='',st='')=>`<span class="w ${cls}" data-k="${k}" data-at="${a}"${st?` style="${st}"`:''}>${t}</span>`;
const BOX=(top,inner,st='')=>`<div style="position:absolute;top:${top}px;left:70px;right:250px;text-align:left;${st}">${inner}</div>`;
const EB=(t,a)=>`<div class="sans" style="font-size:38px;color:${A};letter-spacing:.12em">${W(t,a)}</div>`;
const CTA=(l1,l2,a=0.05)=>BOX(560,`<div class="mid" style="font-size:104px">${W(l1,a)}<br>${W(l2,a+0.3,'pop','gold')}</div><div style="height:70px"></div>${W('<span class="chip" style="font-size:64px">banderin.es</span>',a+0.8,'slam')}`);
// «Tu primer torneo: lo que imaginas y lo que pasa» · prueba · sin voz
const P=[['Una salida tranquila.','Te miran doce personas y la bola avanza un metro.'],['Un birdie para el recuerdo.','Un 9 en el par 3. También se recuerda.'],['Ganar el premio.','Te toca una gorra en el sorteo.'],['No volver nunca más.','Esa noche ya buscas el siguiente.']];
const sp=(a,b)=>`<div style="position:absolute;top:250px;left:70px;right:250px;text-align:left"><div style="background:rgba(244,239,227,.1);border:3px dashed rgba(242,210,126,.6);border-radius:34px;padding:40px 44px;min-height:440px"><div class="sans" style="font-size:36px;color:${A};letter-spacing:.12em">LO QUE IMAGINAS</div><div style="font-family:ISerif;font-size:84px;line-height:1.08;margin-top:22px">${W(a,0.05,'pop')}</div></div><div style="height:36px"></div><div class="card" style="width:auto;min-height:480px;padding:40px 44px"><div class="sans" style="font-size:36px;color:${R};letter-spacing:.12em">LO QUE PASA</div><div style="font-size:66px;line-height:1.15;font-weight:800;margin-top:22px">${W(b,1.1,'slam')}</div></div></div>`;
const sc=[{t0:0,t1:2.4,noin:1,html:BOX(470,`<div class="big" style="font-size:136px">${W('Tu primer',-0.3)}<br>${W('torneo de golf.',-0.2)}</div><div style="height:40px"></div><div class="sans" style="font-size:64px">${W('Lo que imaginas y lo que pasa.',0.1,'pop','gold')}</div>`)}];
P.forEach(([a,b],i)=>{const t0=2.4+i*4;sc.push({t0,t1:t0+4,still:1,flash:1,html:sp(a,b)})});
sc.push({t0:18.4,t1:21.6,flash:1,html:CTA('El siguiente','lo encuentras en')});
const CFG={dur:21.5,src:'',scenes:sc};CFG.pops=P.map((_,i)=>3.5+i*4);

document.getElementById('bg').style.background='radial-gradient(60% 40% at 30% 25%,#4a2340 0%,#26121f 50%,#10070d 100%)';document.body.style.background='#10070d';
