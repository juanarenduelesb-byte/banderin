const K=1.07, f=x=>+(x/K).toFixed(2);
const A='#F2D27E', B='#F4EFE3';
const W=(txt,a,k='pop',cls='')=>`<span class="w ${cls}" data-k="${k}" data-at="${a}">${txt}</span>`;
const words=(s,t0,step,k='pop',cls='')=>s.split(' ').map((w,i)=>W(w,(t0+i*step).toFixed(2),k,cls)).join(' ');
// Hoyo: tee abajo (450,930), green arriba (450,160)
const HOLE=inner=>`<svg width="840" height="930" viewBox="0 0 900 1000" style="margin-top:30px">
 <path d="M330,990 C250,760 300,560 340,420 C370,300 330,170 360,90 L560,70 C600,190 560,330 590,450 C630,600 660,780 590,990 Z" fill="#1b4a33" stroke="rgba(244,239,227,.14)" stroke-width="3"/>
 <ellipse cx="450" cy="160" rx="135" ry="95" fill="#2b6a48"/>
 <rect x="400" y="905" width="100" height="50" rx="12" fill="#2b6a48"/>
 <line x1="452" y1="160" x2="452" y2="60" stroke="${B}" stroke-width="5"/><path d="M455,62 L505,76 L455,92Z" fill="${A}"/><circle cx="452" cy="162" r="9" fill="#0b2318"/>
 ${inner}</svg>`;
const SHOT=(d,c,at,dur=0.45,dash='')=>`<path class="w" data-k="draw" data-at="${at}" data-d="${dur}" d="${d}" fill="none" stroke="${c}" stroke-width="9" stroke-linecap="round" ${dash}/>`;
const BALL=(x,y,c,at,k='pop',id='')=>`<circle class="w" data-k="${k}" data-at="${at}" cx="${x}" cy="${y}" r="17" fill="${c}" stroke="#0b2318" stroke-width="4"/>`;
const RING=(x,y,at)=>`<circle class="w" data-k="ring" data-at="${at}" cx="${x}" cy="${y}" r="40" fill="none" stroke="${A}" stroke-width="7"/>`;
const TAG=(x,y,t,c,at,w=190)=>`<g class="w" data-k="pop" data-at="${at}"><rect x="${x-w/2}" y="${y-40}" width="${w}" height="76" rx="38" fill="${c}"/><text x="${x}" y="${y+12}" text-anchor="middle" font-family="IS" font-weight="700" font-size="40" fill="#123323">${t}</text></g>`;
const RTAG=(x,y,at,w=190)=>`<rect class="w" data-k="ring" data-at="${at}" x="${x-w/2-12}" y="${y-52}" width="${w+24}" height="100" rx="50" fill="none" stroke="${A}" stroke-width="7"/>`;
const LEG=`<div style="display:flex;gap:40px;font-size:32px;font-weight:600;margin-top:18px;opacity:.8"><span><span style="color:${A}">●</span> Tú</span><span><span style="color:${B}">●</span> Tu pareja</span></div>`;
const TITLE=(eb,t,a)=>`<div class="eb">${W(eb,0)}</div><div class="big">${W(t,a,'slam','gold')}</div>`;
const LG=a=>W(LEG,a);
const BAR=(lab,n,max,at,gold)=>`<div style="display:flex;align-items:center;gap:24px;width:880px;margin:14px 0"><div style="width:250px;text-align:right;font-size:40px;font-weight:700">${lab}</div>
 <div style="flex:1;height:58px;position:relative"><div class="w" data-k="right" data-at="${at}" style="height:58px;width:${Math.max(6,100*n/max)}%;border-radius:29px;background:${gold?A:'rgba(244,239,227,.35)'}"></div></div>
 <div style="width:90px;font-family:ISerif;font-size:58px;color:${gold?A:B}">${W(n,at+0.15)}</div></div>`;
const CFG={dur:f(29.9)+1.2,src:'Reglas de Golf (R&A) 22 y 23 · Procedimientos del Comité 9B y 9C · datos de banderin.es a 18/12/2026 (golfdirecto.com, NextCaddy y federaciones)',scenes:[
{t0:0,t1:f(4.85),flash:1,html:`<div class="eb">${W('Torneos por parejas',0)}</div>
 <div style="display:flex;flex-direction:column;gap:22px;align-items:center">${[['Scramble',0.07],['Fourball',0.88],['Greensome',1.8],['Foursome',2.56]].map(([w,t])=>W(`<span class="chip" style="font-size:78px;padding:16px 56px">${w}</span>`,f(t),'slam')).join('')}</div>
 <div class="mid" style="margin-top:56px">${W('¿Cuál es cuál?',f(3.4),'pop')}</div>`},
{t0:f(4.85),t1:f(8.7),html:`${TITLE('Regla 23','Fourball',f(4.92)-f(4.85))}
 <div class="sans" style="font-size:58px;margin-top:14px">${words('Cada uno juega su bola',f(5.57)-f(4.85),0.12)}</div>
 ${LG(0.3)}${HOLE(SHOT('M430,925 Q330,720 370,540',A,f(5.9)-f(4.85))+BALL(370,540,A,f(6.35)-f(4.85))+SHOT('M370,540 Q380,330 425,190',A,f(6.7)-f(4.85))+BALL(425,190,A,f(7.1)-f(4.85))
  +SHOT('M470,925 Q600,700 540,500',B,f(6.2)-f(4.85))+BALL(540,500,B,f(6.6)-f(4.85))+SHOT('M540,500 Q520,300 470,175',B,f(6.9)-f(4.85))+BALL(470,175,B,f(7.3)-f(4.85))
  +TAG(215,330,'Tú: 5',A,f(7.4)-f(4.85),220)+TAG(690,330,'Pareja: 4',B,f(7.5)-f(4.85),250)+RTAG(690,330,f(7.8)-f(4.85),250))}
 <div class="sans gold" style="font-size:60px;margin-top:10px">${W('Cuenta la mejor',f(7.76)-f(4.85),'slam')}</div>`},
{t0:f(8.7),t1:f(12.1),flash:1,html:`${TITLE('Regla 22','Foursome',f(8.76)-f(8.7))}
 <div class="sans" style="font-size:58px;margin-top:14px">${words('Una sola bola',f(9.6)-f(8.7),0.14)}</div>
 ${LG(0.3)}${HOLE(SHOT('M450,925 Q340,720 380,540',A,f(10.59)-f(8.7))+BALL(380,540,A,f(11.0)-f(8.7))+TAG(240,560,'Tú',A,f(10.7)-f(8.7))
  +SHOT('M380,540 Q560,400 500,280',B,f(11.28)-f(8.7))+BALL(500,280,B,f(11.65)-f(8.7))+TAG(660,330,'Pareja',B,f(11.4)-f(8.7),220)
  +SHOT('M500,280 Q480,210 452,162',A,f(11.75)-f(8.7),0.3))}
 <div class="sans gold" style="font-size:60px;margin-top:10px">${words('Golpe tú, golpe yo',f(10.59)-f(8.7),0.2)}</div>`},
{t0:f(12.1),t1:f(16.8),html:`${TITLE('Pareja','Greensome',f(12.16)-f(12.1))}
 <div class="sans" style="font-size:58px;margin-top:14px">${words('Salís los dos y elegís',f(13.04)-f(12.1),0.17)}</div>
 ${LG(0.3)}${HOLE(SHOT('M430,925 Q310,720 360,560',A,f(13.1)-f(12.1))+BALL(360,560,A,f(13.55)-f(12.1))
  +SHOT('M470,925 Q620,700 545,500',B,f(13.4)-f(12.1))+BALL(545,500,B,f(13.85)-f(12.1))
  +`<g class="w" data-k="fade" data-at="${f(14.4)-f(12.1)}"><circle cx="360" cy="560" r="17" fill="${A}"/></g>`+RING(545,500,f(14.56)-f(12.1))
  +SHOT('M545,500 Q580,330 480,240',A,f(15.5)-f(12.1))+BALL(480,240,A,f(15.9)-f(12.1))
  +SHOT('M480,240 Q470,190 452,162',B,f(16.15)-f(12.1),0.3))}
 <div class="sans gold" style="font-size:60px;margin-top:10px">${words('Y desde ahí, alternos',f(15.16)-f(12.1),0.18)}</div>`},
{t0:f(16.8),t1:f(21.5),flash:1,html:`${TITLE('Pareja','Scramble',f(16.88)-f(16.8))}
 <div class="sans" style="font-size:58px;margin-top:14px">${words('Tiráis los dos y elegís',f(17.73)-f(16.8),0.17)}</div>
 ${LG(0.3)}${HOLE(SHOT('M430,925 Q300,720 355,580',A,f(17.73)-f(16.8))+BALL(355,580,A,f(18.15)-f(16.8))
  +SHOT('M470,925 Q600,720 520,470',B,f(18.0)-f(16.8))+BALL(520,470,B,f(18.45)-f(16.8))
  +`<g class="w" data-k="fade" data-at="${f(18.9)-f(16.8)}"><circle cx="355" cy="580" r="17" fill="${A}"/></g>`+RING(520,470,f(19.04)-f(16.8))
  +SHOT('M520,470 Q560,330 500,230',A,f(19.9)-f(16.8))+BALL(500,230,A,f(20.3)-f(16.8))
  +SHOT('M520,470 Q450,320 430,205',B,f(20.2)-f(16.8))+BALL(430,205,B,f(20.6)-f(16.8))+RING(430,205,f(20.9)-f(16.8)))}
 <div class="sans gold" style="font-size:60px;margin-top:10px">${words('Y los dos, desde ahí',f(19.56)-f(16.8),0.18)}</div>`},
{t0:f(21.5),t1:f(27.6),html:`<div class="eb">${W('Hasta el 31 de enero, en España',0)}</div>
 <div style="font-family:ISerif;font-size:330px;line-height:.9;color:${A}"><span class="w" data-k="count" data-n="95" data-at="${f(23.12)-f(21.5)}">95</span></div>
 <div class="sans" style="font-size:62px;margin:10px 0 50px">${words('torneos por parejas',f(23.92)-f(21.5),0.15)}</div>
 ${BAR('Scramble',44,44,f(25.8)-f(21.5),1)}${BAR('Fourball',37,44,f(26.15)-f(21.5))}${BAR('Greensome',11,44,f(26.4)-f(21.5))}${BAR('Foursome',3,44,f(26.6)-f(21.5))}`},
{t0:f(27.6),t1:f(29.9)+1.3,flash:1,html:`<div class="big">${W('Guárdalo',0.05,'slam','gold')}</div>
 <div class="mid" style="margin-top:20px">${words('para tu próximo torneo en pareja',0.35,0.1)}</div><div style="height:70px"></div>
 ${W('<span class="chip" style="font-size:96px;padding:28px 70px">banderin.es</span>',1.1,'slam')}`}
]};
CFG.hits=[5.9,6.2,10.59,13.1,13.4,17.73,18.0].map(f);
