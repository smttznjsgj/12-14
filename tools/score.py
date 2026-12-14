"""Offline score, wind and foley for Long Winter. Requires NumPy."""
import numpy as np
import wave
from pathlib import Path
dst=Path(__file__).resolve().parents[1]/'game/audio'
rng=np.random.default_rng(103)
sr=24000
pi=np.pi
def time(s): return np.arange(round(s*sr))/sr
def save(name,a,level=.72):
    a=np.array(a)
    a*=level/(.0001+abs(a).max())
    with wave.open(str(dst/(name+'.wav')),'wb') as f:
        f.setparams((1,2,sr,0,'NONE',''))
        f.writeframes((np.tanh(a)*32760).astype('<i2').tobytes())
def note(n,dur,pad=0):
    t=time(dur)
    f=440*2**((n-69)/12)
    phase=2*pi*f*t+.008*np.sin(t*28)
    tone=np.sin(phase)+.33*np.sin(phase*2.001)+.14*np.sin(phase*3.009)+.045*np.sin(phase*5.012)
    if pad:
        return (tone+.6*np.sin(phase*1.004))*np.sin(pi*t/dur)**1.6
    return tone*(1-np.exp(-t*150))*np.exp(-t*2.3)*np.minimum(1,(dur-t)*12)
def noise(t,rate):
    return np.interp(t,np.linspace(0,t[-1],int(rate*t[-1])+2),rng.standard_normal(int(rate*t[-1])+2))
# The same falling minor sixth and bell response recur across five arrangements.
mel=[[76,74,69,0,72,71],[69,0,0,64,0,0],[67,69,72,0,76,0],[74,0,71,0,67,0],
     [76,0,81,0,79,76],[74,72,0,69,0,0],[71,72,74,0,68,0],[69,0,0,0,0,0]]
chords=[(45,52,60),(41,48,57),(36,43,52),(43,50,59),(41,48,57),(38,45,53),(40,47,56),(45,52,60)]
for k,(name,beat) in enumerate([('birch',.49),('street',.54),('wrong',.55),('memory',.59),('hearth',.46),('mirror',.315),('radio',.21)]):
    music=np.zeros(round(sr*beat*96))
    def add(when,s,v):
        i=int(when*beat*sr)
        a=min(len(s),len(music)-i)
        music[i:i+a]+=s[:a]*v
        if a<len(s):music[:len(s)-a]+=s[a:]*v
    for bar in range(16):
        chord=chords[bar%8]
        for i,n in enumerate(chord):
            add(bar*6,note(n,beat*8,1),.18 if k!=5 else .31)
        seq=mel[bar%8] if k!=2 else mel[bar%3]
        for j,n in enumerate(seq):
            start=bar*6+j
            if n:
                add(start,note(n+(12 if bar>=8 and k!=3 else 0),2.2),.38 if j else .49)
                if k in (2,3) or (k==1 and bar>11):add(start+.04,note(n-1,1.8),.11)
            if k not in (2,3) and (j%2==0 or bar>=8 or k==5):
                add(start,note(chord[j%3]+(12 if j else 0),1.75),.22)
            if k==5 and j%3==0:
                t=time(.52)
                add(start,np.sin(300*t-5*np.exp(-35*t))*np.exp(-9*t),.8)
    for delay in [.17,.31,.57,.68]:music+=np.roll(music,int(sr*delay))*.13
    if k==6:music=np.tanh(music*2)+rng.standard_normal(len(music))*.032
    save(name,music)
t=time(24)
a=sum(noise(t,rate)*v for rate,v in [(80,.8),(310,.4),(870,.19),(6000,.036)])
a=a*(.62+.22*np.sin(pi*t/3)+.16*np.cos(pi*t/6))+.04*np.sin(2*pi*293*t+6*np.cos(pi*t/6))
save('wind',a*np.minimum(1,np.minimum(t,24-t)*3))
for name,dur,rate,pitch in [('step',.25,390,85),('swish',.31,1400,240),('hit',.23,290,79),('root',.75,340,54),('bark',.48,190,112),('breath',1.4,1900,0),('door',1.3,91,170),('pulse',.35,65,52),('ember',.48,740,0)]:
    t=time(dur)
    a=noise(t,rate)*.31+noise(t,8000)*.045
    if name=='bark':a+=np.tanh(4*np.sin(2*pi*(160*t-70*t*t)+np.sin(t*65)*2))
    elif name=='door':a+=.43*np.sin(2*pi*(170*t+42*t*t)+2*np.sin(t*27))
    elif name=='pulse':a=.9*np.sin(2*pi*56*t)
    elif pitch:a+=.49*np.sin(2*pi*pitch*t-8*np.exp(-22*t))
    if name in ('swish','breath','door'):a*=np.sin(pi*t/dur)**2
    else:a*=(1-np.exp(-220*t))*np.exp(-5*t/dur)
    save(name,a)
for name,n in [('chime',81),('pick',64),('turn',57),('alarm',47),('show',72)]:
    save(name,note(n,1.2)+.48*note(n+7,1.2))
