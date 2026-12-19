"""Build seamless scalar fields, packed channels and original 48 kHz score stems for EXILE."""
import numpy as np
from pathlib import Path
import zlib, struct, wave, hashlib
root=Path(__file__).resolve().parents[1]
target=root/'game'/'production'
rng=np.random.default_rng(8061)
tau=np.pi*2
def png(path,values):
    data=(np.clip(values,0,1)*255+.5).astype(np.uint8)
    h,w,c=data.shape
    def chunk(key,val):
        return struct.pack('>I',len(val))+key+val+struct.pack('>I',zlib.crc32(key+val))
    raw=b''.join(b'\0'+row.tobytes() for row in data)
    path.write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',w,h,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(raw,6))+chunk(b'IEND',b''))
    print(path.name,w,h,hashlib.sha256(path.read_bytes()).hexdigest(),flush=True)
n=1024
v,u=np.mgrid[:n,:n].astype(np.float32)/n
def noise(x,y=None):
    a=rng.normal(size=(x,y or x)).astype(np.float32)
    def interp(b,count):
        f=np.arange(n)*count/n
        i=f.astype(int)
        w=(f-i).astype(np.float32)
        w=w*w*(3-2*w)
        return b[:,i]+(b[:,(i+1)%count]-b[:,i])*w
    return interp(interp(a,y or x).T,x).T
def bake(name,h,c,r,m,scale):
    x=(np.roll(h,1,1)-np.roll(h,-1,1))*scale
    y=(np.roll(h,-1,0)-np.roll(h,1,0))*scale
    length=np.sqrt(1+x*x+y*y)
    normal=np.dstack((x/length,y/length,1/length))*.5+.5
    ao=np.minimum(1.,1.+np.minimum(0,h)*.14)
    packed=np.dstack((ao,r+np.zeros_like(h),m+np.zeros_like(h)))
    grey=np.dstack((c,c,c))
    for tag,tex in [('base',grey),('n',normal),('orm',packed)]:
        png(target/(name+'_'+tag+'.png'),tex)
f=noise(6)*.6+noise(15)*.3+noise(32)*.22+noise(80)*.1
s=noise(180)*.16+noise(420)*.12+noise(860)*.14
grit=rng.normal(size=(n,n)).astype(np.float32)
dunes=np.sin(tau*(v*22+f*.48+np.sin(u*tau*2)*.65))
rock=abs(noise(13)+.32*f+noise(64)*.17)
h=np.minimum(1,rock*2.7)+s*.32+grit*.02+f*.4-.8
bake('basalt',h,.91+.105*h+.055*s,.82+s*.07,.025,1.22)
h=dunes*.16+grit*.042+f*.16+s*.19
bake('regolith',h,.9+h*.13+grit*.017,.88+s*.14,0,1.35)
h=noise(30,9)*.12+s*.21+grit*.012
bake('frost',h,.9+.08*h+grit*.04,.64+f*.09,np.maximum(0,grit-1.55)*.28,1.5)
seam=(np.minimum(abs(np.mod(u*2+.5,1)-.5),abs(np.mod(v*4+.5,1)-.5))<.008)
h=.02*grit+.08*s-.45*seam
bake('ceramic',h,.92+f*.009-seam*.31+.025*grit,.39+.07*s,.065,1.22)
scrape=(noise(670,28)>1.98).astype(np.float32)
oxide=np.clip((noise(28)+f+s-.8)*1.5,0,1)
h=.035*grit+.09*s-.22*scrape-.2*oxide
bake('alloy',h,.89+.035*grit-.15*oxide+.12*scrape,.48+.26*oxide+.08*s,.32-.14*oxide+.45*scrape,1.24)
rate=48000
seconds=24
def tone(freq,t,drift=0):
    return np.sin(tau*freq*t+drift)
def wavefile(name,track):
    dest=target/(name+'.wav')
    with wave.open(str(dest),'wb') as w:
        w.setnchannels(1);w.setsampwidth(2);w.setframerate(rate)
        w.writeframes(np.round(np.clip(track,-.99,.99)*32767).astype('<i2').tobytes())
    print(dest.name,'peak',max(abs(track)),flush=True)
def line(track,start,seconds,freq,kind,gain=1):
    t=np.arange(int(rate*seconds))/rate
    w=t/seconds
    if kind=='glass':
        drift=.13*tone(3.2,t)
        v=tone(freq,t,drift)+.21*tone(2.005*freq,t)+.12*tone(3.99*freq,t)
        v*=np.minimum(t*35,1)*np.exp(-w*4.7)*(1-w)
    elif kind=='swell':
        v=(tone(freq,t)+tone(1.005*freq,t)+.27*tone(2*freq,t))*np.sin(np.pi*w)**2
    elif kind=='choir':
        p=tau*freq*t+.28*tone(4.3,t)+.13*tone(2.7,t)
        v=(np.sin(p)+.55*np.sin(p*2)+.17*np.sin(p*3)+.1*np.sin(p*5))*np.sin(np.pi*w)**1.4
    elif kind=='tick':
        v=(tone(freq,t)+rng.normal(size=len(t))*.22)*np.minimum(1,t*680)*np.exp(-t*39)
    elif kind=='kick':
        v=tone(freq,t,.22*tone(33,t))*np.minimum(1,t*35)*np.exp(-t*4.)
    dest=(np.arange(len(t))+round(start*rate))%len(track)
    track[dest]+=v*gain
def score():
    parts=np.zeros((5,seconds*rate))
    chords=[(110,164.81,246.94),(87.31,130.81,220),(98,146.83,246.94),(82.41,123.47,196)]
    for i,ch in enumerate(chords):
        at=i*6
        for j,freq in enumerate(ch):
            line(parts[0],at-2.+j*.2,8.2,freq,'swell',.088-j*.016)
        for j,step in enumerate([0,2,3,6]):
            f=[ch[0]*4,ch[1]*4,ch[2]*2,ch[1]*2][j]
            line(parts[1 if j<3 else 2],at+step*.75,3.4,f,'glass',.19)
            line(parts[1 if j<3 else 2],at+step*.75+.56,2.8,f*.998,'glass',.046)
        for beat in range(8):
            if beat not in [4,5]:
                line(parts[3],at+beat*.75,.18,720 if beat%2 else 1420,'tick',.04)
            if beat in [0,3,6]:
                line(parts[3],at+beat*.75,1.37,ch[0]/2,'kick',.23)
        line(parts[4],at-1,5.5,ch[2],'choir',.115)
        line(parts[4],at+2,4.7,ch[1],'choir',.068)
    for stem,track in zip(['drift','interval','answer','wheel','haven'],parts):
        wavefile(stem,track)
score()
for bank in ['step','servo','tools','water']:
    for i in range(4):
        t=np.arange(int(.37*rate))/rate
        k=1+.11*i
        a=rng.normal(size=len(t))
        noise_lp=np.convolve(a,np.ones(24)/24,mode='same')
        if bank=='step':
            sig=(.3*tone(97*k,t,-tau*t*t*220)+.61*noise_lp)*np.exp(-t*33)+.26*noise_lp*np.exp(-abs(t-.076)*31)
        elif bank=='servo':
            sig=.2*tone(240*k,t,7*tone(8,t))*np.exp(-t*12)+.35*noise_lp*np.exp(-abs(t-.112)*75)
        elif bank=='tools':
            sig=.16*tone(1420*k,t)*np.exp(-t*24)+.57*noise_lp*np.exp(-t*12)+.11*tone(94,t)*np.exp(-t*17)
        else:
            sig=noise_lp*np.exp(-t*9)*.62+tone(400,t,2400*t*t)*np.exp(-abs(t-.08)*41)*.11
        wavefile(bank+str(i),sig*np.minimum(t*990,1)*np.minimum((.37-t)*100,1))
