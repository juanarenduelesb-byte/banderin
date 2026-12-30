const A='#F2D27E',B='#F4EFE3',G='#123323',R='#E0574F',V='#5FBF7F';
const W=(t,a,k='pop',cls='',st='')=>`<span class="w ${cls}" data-k="${k}" data-at="${a}"${st?` style="${st}"`:''}>${t}</span>`;
const BOX=(top,inner,st='')=>`<div style="position:absolute;top:${top}px;left:70px;right:250px;text-align:left;${st}">${inner}</div>`;
const EB=(t,a)=>`<div class="sans" style="font-size:38px;color:${A};letter-spacing:.12em">${W(t,a)}</div>`;
const CTA=(l1,l2,a=0.05)=>BOX(560,`<div class="mid" style="font-size:104px">${W(l1,a)}<br>${W(l2,a+0.3,'pop','gold')}</div><div style="height:70px"></div>${W('<span class="chip" style="font-size:64px">banderin.es</span>',a+0.8,'slam')}`);
// «Antes de tu primer torneo, comprueba esto» · prueba · Regla 3.3b (Reglas de Golf 2023, R&A/RFEG)
const C=[['Licencia federativa en vigor','La piden casi todos para inscribirte.'],['Tu hándicap a mano','Lo vas a necesitar al apuntarte.'],['La fecha de cierre','Muchos cierran la inscripción días antes.'],['Llegar con tiempo','Recoger la tarjeta y calentar sin prisa.'],['Firmar la tarjeta','Si no la certificas, te descalifican. Regla 3.3b.']];
const row=(t,d,a,i)=>`<div style="display:flex;gap:30px;align-items:flex-start;margin-bottom:38px"><svg width="74" height="74" viewBox="0 0 74 74" style="flex:none"><rect x="3" y="3" width="68" height="68" rx="16" fill="none" stroke="${B}" stroke-width="5" opacity=".6"/><path class="w" data-k="draw" data-d="0.35" data-at="${a+0.4}" d="M17 38 L32 52 L58 22" fill="none" stroke="${A}" stroke-width="9" stroke-linecap="round" stroke-linejoin="round"/></svg><div><div style="font-weight:800;font-size:52px;line-height:1.1">${W(t,a,'left')}</div><div style="font-size:38px;opacity:.8;margin-top:8px;line-height:1.25">${W(d,a+0.3,'pop')}</div></div></div>`;
const sc=[{t0:0,t1:2.5,noin:1,html:BOX(470,`<div class="big" style="font-size:132px">${W('Antes de',-0.3)}<br>${W('tu primer torneo,',-0.2)}<br>${W('comprueba esto.',-0.1,'pop','gold')}</div>`)}];
let h='';C.forEach(([t,d],i)=>h+=row(t,d,0.2+i*2.6,i));
sc.push({t0:2.5,t1:16.6,still:1,html:BOX(300,`${EB('LISTA PARA TU PRIMER TORNEO',0)}<div style="height:50px"></div>${h}`)});
sc.push({t0:16.6,t1:20.4,flash:1,html:BOX(470,`<div class="mid" style="font-size:108px">${W('Guárdalo',0.05)}<br>${W('para ese día.',0.3,'pop','gold')}</div><div style="height:60px"></div><div class="sans" style="font-size:52px">${W('Y el torneo, en',0.8)}</div><div style="height:30px"></div>${W('<span class="chip" style="font-size:56px">banderin.es</span>',1.1,'slam')}`)});
const CFG={dur:20.3,src:'Regla 3.3b · Reglas de Golf 2023 (R&A · RFEG)',scenes:sc};CFG.pops=C.map((_,i)=>2.5+0.6+i*2.6);

document.getElementById('bg').style.background='radial-gradient(60% 40% at 30% 25%,#2a3a63 0%,#151f38 50%,#080c18 100%)';document.body.style.background='#080c18';
