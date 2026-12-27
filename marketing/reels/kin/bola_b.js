// variante b del gancho (reel de prueba)
var HOOKTXT, HOOKSH;
// «Lo que dice de ti tu bola de golf» · formato meme (fondo crema, texto negro), voz Gerard, voz acelerada ×1,08
// Fórmula: «Lo que dice de ti» (nueva, de la investigación de formatos del 27/12). Datos de banderin.es a 27/12/2026.
const W=(txt,a,k='pop',cls='')=>`<span class="w ${cls}" data-k="${k}" data-at="${a}">${txt}</span>`;
const F=1.08, T=x=>+(x/F).toFixed(2);
const ST=`<style>#bg{background:#F4EFE3!important}#rings{display:none}body{color:#111}#logo{color:#123323}#logo path{fill:#123323}#bar{background:#123323}#src{color:#123323}#flash{background:#fff}
.cap{position:absolute;top:240px;left:70px;right:250px;text-align:left;font-weight:800;font-size:84px;line-height:1.04;letter-spacing:-.02em;color:#111}
.num{position:absolute;top:200px;left:70px;font-weight:700;font-size:30px;letter-spacing:.2em;color:#8A6A2E}
.hl{display:inline-block;background:#F2D27E;color:#111;font-weight:800;font-size:66px;line-height:1.1;padding:16px 28px;border-radius:14px;margin:8px 0;text-align:left;max-width:740px}
.ballw{position:absolute;left:40px;right:220px;top:500px;display:flex;justify-content:center}
.pl{position:absolute;left:70px;right:250px;top:1180px;display:flex;flex-direction:column;align-items:flex-start}
</style>`;
// bola: base con hoyuelos; v = variante
const DIMP=(()=>{let s='';for(let r=0;r<7;r++)for(let c=0;c<7;c++){const x=40+c*40+(r%2)*20,y=40+r*40;if((x-160)**2+(y-160)**2<125**2)s+=`<circle cx="${x}" cy="${y}" r="9" fill="rgba(0,0,0,.07)"/>`;}return s;})();
let BID=0;const BALL=(v)=>{const u='b'+(BID++);const fill={nueva:'#ffffff',lago:'#cfd9b8',amarilla:'#F5D33A',practicas:'#f4f4f0',mia:'#ffffff',vieja:'#d9d4c6'}[v];
 let extra='';
 if(v=='nueva')extra=`<path d="M95 70 l10 -22 l10 22 l22 10 l-22 10 l-10 22 l-10 -22 l-22 -10z" fill="#fff" stroke="#F2D27E" stroke-width="4"/>`;
 if(v=='lago')extra=`<path d="M60 210 q40 -30 80 0 q30 20 60 -10" stroke="#6f8f3a" stroke-width="16" fill="none" stroke-linecap="round" opacity=".75"/><path d="M190 90 q20 30 0 60" stroke="#6f8f3a" stroke-width="12" fill="none" opacity=".6"/><circle cx="110" cy="120" r="10" fill="#7aa7c7" opacity=".7"/><circle cx="215" cy="200" r="7" fill="#7aa7c7" opacity=".7"/>`;
 if(v=='practicas')extra=`<rect x="35" y="148" width="250" height="26" fill="#C8372D"/><rect x="35" y="148" width="250" height="26" fill="none"/>`;
 if(v=='mia')extra=`<text x="160" y="185" text-anchor="middle" font-family="Comic Sans MS,cursive" font-size="78" font-weight="700" fill="#1a1a1a" transform="rotate(-12 160 170)">MÍA</text>`;
 if(v=='vieja')extra=`<path d="M70 110 l60 25 M180 70 l40 50 M90 220 l80 -20 M200 190 l30 40" stroke="#7d7464" stroke-width="6" stroke-linecap="round"/><path d="M120 250 q30 -10 60 5" stroke="#8b6b45" stroke-width="18" opacity=".45" fill="none"/><text x="160" y="140" text-anchor="middle" font-family="IS" font-weight="700" font-size="40" fill="#8b8575" opacity=".8">2019</text>`;
 return `<svg width="700" height="700" viewBox="0 0 320 320"><defs><radialGradient id="g${u}" cx="38%" cy="32%" r="75%"><stop offset="0" stop-color="#fff"/><stop offset=".55" stop-color="${fill}"/><stop offset="1" stop-color="#9a9a90"/></radialGradient><clipPath id="c${u}"><circle cx="160" cy="160" r="125"/></clipPath></defs>
 <ellipse cx="160" cy="300" rx="110" ry="14" fill="rgba(0,0,0,.12)"/><circle cx="160" cy="160" r="125" fill="url(#g${u})"/><g clip-path="url(#c${u})">${DIMP}${extra}</g></svg>`;};
const ITEM=(n,cap,v,lines)=>`<div class="num">${W(n+' / 6',0)}</div><div class="cap">${W(cap,0.0,'pop')}</div><div class="ballw">${W(BALL(v),0.1,'drop')}</div>
 <div class="pl">${lines.map(([t,a])=>W(`<span class="hl">${t}</span>`,a,'slam')).join('')}</div>`;
HOOKTXT=`${W('Enséñame',-0.3)}<br>${W('tu bola',-0.3)}<br>${W('y te digo',-0.3)}<br>${W('cómo juegas',-0.3)}`;HOOKSH=0.85;
const HOOK=typeof HOOKTXT!=='undefined'?HOOKTXT:`${W('Lo que dice',-0.3)}<br>${W('de ti tu bola',-0.3)}<br>${W('de golf',-0.3)}`;
const SH=typeof HOOKSH!=='undefined'?HOOKSH:0;
const SC=[
 [0,2.25,`${ST}<div class="cap" style="top:290px;font-size:104px">${HOOK}</div><div class="ballw" style="top:700px">${W(BALL('nueva'),-0.3,'pop')}</div>`],
 [2.25,7.2,ITEM(1,'La nueva, en el tee del 1','nueva',[['Confías demasiado en ti.',T(4.24)-T(2.25)],['Dura hasta el 3.',T(5.96)-T(2.25)]])],
 [7.2,10.5,ITEM(2,'La del lago','lago',[['No compras bolas.',T(8.1)-T(7.2)],['Las rescatas.',T(9.44)-T(7.2)]])],
 [10.5,13.85,ITEM(3,'La amarilla','amarilla',[['O no ves bien…',T(11.48)-T(10.5)],['o quieres que te vean.',T(12.44)-T(10.5)]])],
 [13.85,18.45,ITEM(4,'La de prácticas, con raya roja','practicas',[['Mejor no preguntamos',T(16.0)-T(13.85)],['de dónde ha salido.',T(17.3)-T(13.85)]])],
 [18.45,22.3,ITEM(5,'La que lleva «mía» en rotulador','mia',[['Ya has perdido',T(20.72)-T(18.45)],['demasiadas.',T(21.3)-T(18.45)]])],
 [22.3,26.8,ITEM(6,'La misma desde 2019','vieja',[['O juegas muy bien…',T(24.28)-T(22.3)],['o no juegas nunca.',T(25.56)-T(22.3)]])],
 [26.8,32.5,`<div class="cap" style="top:300px;font-size:92px">${W('¿Y tú cuál llevas?',0.05,'slam')}</div>
 <div class="pl" style="top:640px">${W('<span class="hl" style="font-size:54px">En Reyes hay</span>',T(29.28)-T(26.8),'pop')}
 <div style="font-family:ISerif;font-size:300px;line-height:1;color:#123323">${W('36',T(30.08)-T(26.8),'slam')}</div>
 ${W('<span class="hl" style="font-size:54px">torneos para perderla.</span>',T(30.88)-T(26.8),'pop')}
 <div style="height:50px"></div>${W('<span class="chip" style="background:#123323;color:#F4EFE3;font-size:80px;padding:24px 60px">banderin.es</span>',T(31.3)-T(26.8),'slam')}</div>`]];
const CFG={dur:+(T(32.4)+SH).toFixed(2),src:'Datos de banderin.es a 27/12/2026 · del 2 al 6 de enero, sin cancelados · fuentes: golfdirecto.com, NextCaddy y federaciones',
 scenes:SC.map(([a,b,h],i)=>({t0:i?T(a)+SH:0,t1:T(b)+SH,flash:i>0&&i<7?1:0,html:h}))};
