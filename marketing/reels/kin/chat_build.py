import json,subprocess,math
W='/home/claude/w/'
def run(c): subprocess.run(c,shell=True,check=True,capture_output=True)
# (clip, start, end, who, text)
L=[('a_nar',0,1.96,'nar',''),
('a_paco',0,1.36,'Paco','¿Alguien juega el 31?'),
('a_luis',0,2.64,'Luis','¿El 31? Tengo cena con mi suegra'),
('a_marta',0,2.96,'Marta','Hay uno que se llama «Torneo Última Oportunidad»'),
('a_paco',1.947,2.88,'Paco','Hecho para ti, Luis'),
('a_luis',2.933,5.76,'Luis','¿Y el 1 de enero? Ese día no juega nadie'),
('a_yo',0,4.72,'yo','Hay dos. Uno es a 9 hoyos, con 3 palos y el putter'),
('a_marta',3.467,6.0,'Marta','Con la resaca, 3 palos me sobran'),
('a_yo',5.067,6.24,'yo','Están todos aquí'),
('link',0,0,'link',''),
('a_paco',3.333,5.12,'Paco','Me apunto al de Última Oportunidad'),
('a_nar',2.213,6.24,'close','')]
t=0.15; segs=[]; msgs=[]; inputs=[]; flt=[]
for i,(c,s,e,q,tx) in enumerate(L):
    if c=='link':
        msgs.append([round(t-0.25,2),'link','',0]); t+=0.35; continue
    if q=='close': t+=0.3; close_t=t
    d=e-s+0.08
    run(f'ffmpeg -y -ss {s} -t {d} -i {W}{c}.mp3 -af "afade=t=out:st={d-0.06}:d=0.06" {W}seg{i}.wav')
    segs.append((i,t))
    if q not in('nar','close'):
        ty=0.45 if q=='yo' else 0
        msgs.append([round(t-0.15,2),q,tx,ty])
    t+=d+(0.12 if q!='nar' else 0.2)
    if q=='close': end_close=t
dur=round(end_close+0.7,2)
json.dump({'msgs':msgs,'close_t':round(close_t,2),'dur':dur},open(W+'chat_tl.json','w'),ensure_ascii=False)
# voice track
ins=''.join(f' -i {W}seg{i}.wav' for i,_ in segs)
fl=';'.join(f'[{k}]adelay={int(tt*1000)}|{int(tt*1000)}[d{k}]' for k,(i,tt) in enumerate(segs))
mx=''.join(f'[d{k}]' for k in range(len(segs)))
run(f'ffmpeg -y{ins} -filter_complex "{fl};{mx}amix=inputs={len(segs)}:normalize=0,apad=whole_dur={dur}[o]" -map "[o]" -ac 1 -ar 44100 {W}a_voice.wav')
print(json.dumps(msgs,ensure_ascii=False),close_t,dur)
