const W=(txt,a,k='pop',cls='')=>`<span class="w ${cls}" data-k="${k}" data-at="${a}">${txt}</span>`;
const words=(s,t0,step,k='pop',cls='')=>s.split(' ').map((w,i)=>W(w,(t0+i*step).toFixed(2),k,cls)).join(' ');
const ROJO='#B5534A';
const BAR=(name,n,a)=>`<div style="width:700px;text-align:left;margin:22px 0">${W(`<div style="font-weight:700;font-size:46px;margin-bottom:12px">${name}</div>`,a,'pop')}
 <div style="display:flex;align-items:center;gap:26px">${W(`<div style="height:70px;width:${Math.round(n/44*520)}px;background:#F2D27E;border-radius:12px"></div>`,(a+0.15).toFixed(2),'left')}
 <div style="font-family:ISerif;font-size:100px;line-height:1;color:#F2D27E"><span class="w" data-k="count" data-n="${n}" data-at="${(a+0.2).toFixed(2)}">${n}</span></div></div></div>`;
const CARD=(t,s,a,r)=>W(`<div class="card" style="width:720px;transform:rotate(${r}deg);margin:14px 0"><b>${t}</b><small>${s}</small></div>`,a,r<0?'left':'right');
const CFG={dur:22.6,src:'Datos de banderin.es a 24/12/2026 · sin torneos cancelados · fuentes: golfdirecto.com, NextCaddy y federaciones',scenes:[
{t0:0,t1:3.15,html:`<style>.sc{padding:0 250px 0 70px !important}</style><div>${W(`<span class="chip" style="background:${ROJO};color:#F4EFE3">Mito</span>`,0.05,'slam')}</div><div style="height:60px"></div>
 <div style="position:relative"><div class="big">${words('«En Navidad, el golf se para.»',0.3,0.17)}</div>
 <div style="position:absolute;left:-30px;right:-30px;top:44%;transform:rotate(-5deg)"><div class="w" data-k="strike" data-at="2.5" style="height:60px;background:#060f0b;width:var(--w)"></div></div></div>`},
{t0:3.15,t1:4.05,flash:1,html:`${W('<span class="chip" style="font-size:150px;padding:30px 90px">Dato</span>',0.05,'slam')}`},
{t0:4.05,t1:8.64,html:`<div class="eb">${W('Del 27 de diciembre a Reyes',0)}</div><div class="mid">${W('hay',1.87)}</div>
 <div style="font-family:ISerif;font-size:420px;line-height:.95;color:#F2D27E"><span class="w" data-k="count" data-n="126" data-at="2.2">126</span></div>
 <div class="sans">${words('torneos en España',3.15,0.18)}</div>`},
{t0:8.64,t1:14.08,still:1,html:`<div class="eb">${W('Del 27/12 al 6/1, por comunidad',0)}</div>
 ${BAR('Andalucía',44,0.05)}${BAR('Comunitat Valenciana',16,1.84)}${BAR('Región de Murcia',14,4.04)}`},
{t0:14.08,t1:17.06,flash:1,html:`<div class="mid" style="font-size:100px">${words('Y en enero, 14 se llaman',0.03,0.2)}</div><div class="big gold" style="margin:10px 0 40px">${W('«de Reyes».',1.84,'slam')}</div>
 ${CARD('Torneo de Reyes','E. G. Montepríncipe · Madrid · 2/1',2.0,-3)}${CARD('Torneo Reyes Magos','La Loma Golf · Córdoba · 3/1',2.2,2)}`},
{t0:17.06,t1:18.6,html:`<div class="big">${W('El turrón',0.05,'slam')}</div><div class="big gold">${W('puede esperar.',0.5,'pop')}</div>`},
{t0:18.6,t1:22.7,flash:1,html:`<div class="mid">${words('Busca el tuyo',0.04,0.2)}</div><div style="height:60px"></div>
 ${W('<span class="chip" style="font-size:96px;padding:28px 70px">banderin.es</span>',1.04,'slam')}
 <div class="sans" style="font-size:44px;font-weight:500;margin-top:44px;opacity:.85">${W('Gratis · torneos de golf amateur de España',1.9)}</div>`}
]};
