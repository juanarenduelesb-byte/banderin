// «¿Cuál de estos torneos existe?» · concurso (fondo oro, tarjetas A/B/C, cuenta atrás) · voz Carola, acelerada ×1,06
// Fórmula 21/«¿qué harías?» con trampa. Torneos reales de banderin.es a 27/12/2026.
const W=(txt,a,k='pop',cls='')=>`<span class="w ${cls}" data-k="${k}" data-at="${a}">${txt}</span>`;
const F=1.06, T=x=>+(x/F).toFixed(2);
const ST=`<style>#bg{background:#F2D27E!important}#rings{display:none}body{color:#123323}#logo{color:#123323}#logo path{fill:#123323}#bar{background:#123323}#src{color:#123323}
.q{position:absolute;top:235px;left:70px;right:250px;text-align:left;font-weight:800;font-size:78px;line-height:1.04;letter-spacing:-.02em}
.opt{display:flex;align-items:center;gap:26px;background:#123323;color:#F4EFE3;border-radius:28px;padding:36px 30px;margin:26px 0;width:740px;text-align:left;box-shadow:0 14px 0 rgba(0,0,0,.18)}
.opt b{display:inline-flex;width:84px;height:84px;border-radius:42px;background:#F2D27E;color:#123323;align-items:center;justify-content:center;font-size:48px;font-weight:800;flex:none}
.opt span.t{font-family:ISerif;font-size:56px;line-height:1.05}
.opts{position:absolute;top:640px;left:70px;right:250px;text-align:left}.opts>.w{display:block}
.ok{position:absolute;right:-14px;top:-30px;transform:rotate(-6deg);background:#2E9E5B;color:#fff;font-weight:800;font-size:32px;padding:8px 18px;border-radius:12px;letter-spacing:.08em}
.cd{position:absolute;left:220px;top:620px;width:440px;height:440px;border-radius:50%;background:#B5534A;color:#fff;display:flex;align-items:center;justify-content:center;font-weight:800;font-size:300px;box-shadow:0 20px 60px rgba(0,0,0,.3)}
</style>`;
const OPT=(l,t,a,okA,sub)=>W(`<div class="opt"><b style="position:relative">${l}${okA!=null?`<span class="w" data-k="slam" data-at="${okA}" style="position:absolute;inset:0;border-radius:42px;background:#2E9E5B;color:#fff;display:flex;align-items:center;justify-content:center;font-size:50px">✓</span>`:''}</b><div><span class="t">${t}</span>${sub?`<div style="font-size:32px;opacity:.85;margin-top:8px">${sub}</div>`:''}</div></div>`,a,'left');
const C=(n,a,d)=>`<div class="w" data-k="show" data-at="${a}" data-d="${d}" style="position:absolute;inset:0;opacity:0"><div class="cd">${n}</div></div>`;
const S0=T(13.5);
const CFG={dur:T(29.1),src:'Datos de banderin.es a 27/12/2026 · del 2 al 6 de enero, sin cancelados · fuentes: golfdirecto.com, NextCaddy y federaciones',scenes:[
{t0:0,t1:S0,still:1,html:`${ST}<div class="q">${W('Solo 1 de estos',-0.3)}<br>${W('torneos existe.',-0.3)}<div style="height:22px"></div>${W('<span style="background:#123323;color:#F2D27E;padding:4px 20px;border-radius:14px">¿Cuál?</span>',T(2.96),'slam')}</div>
 <div class="opts">${OPT('A','«El Décimo»',T(4.0),null)}${OPT('B','Pool del Roscón',T(5.92),null)}${OPT('C','Los Tres Palos',T(8.35),null)}</div>
 ${C(3,T(10.72),T(11.96)-T(10.72))}${C(2,T(11.96),T(12.72)-T(11.96))}${C(1,T(12.72),S0-T(12.72)+0.2)}`},
{t0:S0,t1:T(23.5),still:1,flash:1,html:`<div class="q">${W('Trampa:',0.05,'slam')}<br>${W('existen los 3.',T(14.52)-S0,'pop')}</div>
 <div class="opts">${OPT('A','«El Décimo»',0,T(15.76)-S0,W('Fontanals · Girona · domingo 3/1',T(15.76)-S0))}${OPT('B','Pool Roscón de Reyes',0,T(17.88)-S0,W('R. Aero Club de Santiago · 2 y 3/1',T(17.88)-S0))}${OPT('C','Reyes «3 Palos»',0,T(20.6)-S0,W('Golf Aranjuez · 9 hoyos · 6/1',T(20.6)-S0))}</div>`},
{t0:T(23.5),t1:T(26.8),flash:1,html:`<div class="q" style="font-size:64px">${W('Del 2 al 6 de enero hay',0.05)}</div><div style="position:absolute;top:420px;left:70px;font-family:ISerif;font-size:520px;line-height:1">${W('36',T(25.28)-T(23.5),'slam')}</div><div class="q" style="top:1000px">${W('torneos de golf',T(26.0)-T(23.5))}</div>`},
{t0:T(26.8),t1:T(29.1)+0.1,flash:1,html:`<div class="q" style="font-size:92px;top:330px">${W('¿Qué nombre',0.05,'slam')}<br>${W('le pondrías',0.35)}<br>${W('al tuyo?',0.7,'slam')}</div><div style="position:absolute;top:930px;left:70px">${W('<span class="chip" style="background:#123323;color:#F2D27E;font-size:84px;padding:26px 64px">banderin.es</span>',1.1,'slam')}</div>`}
]};
CFG.ticks=[T(10.72),T(11.96),T(12.72)];
