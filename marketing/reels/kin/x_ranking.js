const A='#F2D27E',B='#F4EFE3',G='#123323',R='#E0574F',V='#5FBF7F';
const W=(t,a,k='pop',cls='',st='')=>`<span class="w ${cls}" data-k="${k}" data-at="${a}"${st?` style="${st}"`:''}>${t}</span>`;
const BOX=(top,inner,st='')=>`<div style="position:absolute;top:${top}px;left:70px;right:250px;text-align:left;${st}">${inner}</div>`;
const EB=(t,a)=>`<div class="sans" style="font-size:38px;color:${A};letter-spacing:.12em">${W(t,a)}</div>`;
const CTA=(l1,l2,a=0.05)=>BOX(560,`<div class="mid" style="font-size:104px">${W(l1,a)}<br>${W(l2,a+0.3,'pop','gold')}</div><div style="height:70px"></div>${W('<span class="chip" style="font-size:64px">banderin.es</span>',a+0.8,'slam')}`);
// «¿Dónde se juega más golf en enero?» · prueba · datos site/data.js a 30/12/2026 (1-31/1/2027, 287 torneos, sin «prueba»)
const D=[[5,'Illes Balears',20],[4,'Andalucía',44],[3,'C. Valenciana',56],[2,'Región de Murcia',58],[1,'Cataluña',59]];
const bar=(p,n,v,a)=>`<div style="margin-bottom:34px"><div style="display:flex;justify-content:space-between;font-weight:800;font-size:48px">${W(p+'. '+n,a,'left')}<span class="w" data-k="count" data-n="${v}" data-at="${a+0.15}" style="color:${A}">0</span></div><div style="height:34px;background:rgba(244,239,227,.15);border-radius:20px;margin-top:10px;overflow:hidden">${W(`<i style="display:block;height:34px;width:${Math.round(760*v/59)}px;background:${A};border-radius:20px"></i>`,a+0.1,'left')}</div></div>`;
const sc=[{t0:0,t1:2.6,noin:1,html:BOX(470,`<div class="big" style="font-size:136px">${W('¿Dónde se juega',-0.3)}<br>${W('más golf',-0.2)}<br>${W('en enero?',-0.1,'pop','gold')}</div>`)}];
let h='';D.forEach(([p,n,v],i)=>h+=bar(p,n,v,0.3+i*1.7));
sc.push({t0:2.6,t1:12.6,still:1,html:BOX(330,`${EB('TORNEOS EN ENERO, POR COMUNIDAD',0)}<div style="height:50px"></div>${h}`)});
sc.push({t0:12.6,t1:15.6,flash:1,html:BOX(500,`<div class="mid" style="font-size:108px">${W('Murcia,',0.05)}<br>${W('a un torneo',0.3)}<br>${W('del primero.',0.55,'pop','gold')}</div>`)});
sc.push({t0:15.6,t1:19.6,flash:1,html:BOX(470,`<div style="font-family:ISerif;font-size:260px;line-height:.9;color:${A}"><span class="w" data-k="count" data-n="287" data-at="0.05">0</span></div><div class="sans" style="font-size:66px;margin-top:20px">${W('torneos en enero.',0.3)}<br>${W('Todos en un sitio.',0.7,'pop','gold')}</div><div style="height:60px"></div>${W('<span class="chip" style="font-size:56px">banderin.es</span>',1.1,'slam')}`)});
const CFG={dur:19.5,src:'Datos de banderin.es a 30/12/2026, del 1 al 31 de enero · incluye torneos de golfdirecto.com',scenes:sc};CFG.pops=D.map((_,i)=>2.9+i*1.7).concat([12.62,15.62]);

document.getElementById('bg').style.background='radial-gradient(60% 40% at 30% 25%,#1d3d4f 0%,#0f2230 50%,#060e14 100%)';document.body.style.background='#060e14';
