"""Build Starling's effects bank from four original source recordings and synthesis."""
from pathlib import Path
import numpy as np
from scipy.io import wavfile
from scipy.signal import butter,sosfilt,resample_poly
R=24000
base=Path(__file__).parent
out=base.parent/'audio'
out.mkdir(exist_ok=True)
rng=np.random.default_rng(922)
def time(n): return np.arange(round(n*R))/R
def norm(x): return x/max(np.abs(x).max(),.000001)
def source(name):
 rate,a=wavfile.read(base/(name+'.wav'))
 return norm(resample_poly(a.mean(axis=1),R,rate))
def band(x,lo,hi): return sosfilt(butter(2,[lo,hi],btype='bandpass',fs=R,output='sos'),x)
def noise(t,lo,hi): return norm(band(rng.normal(size=len(t)),lo,hi))
def osc(freq): return np.sin(np.cumsum(freq)*2*np.pi/R)
def save(name,x,loop=False):
 x=x.copy()
 if loop:
  k=R//3
  x[-k:]=x[-k:]*np.linspace(1,0,k)+x[:k]*np.linspace(0,1,k)
  x=x[k:]
 else:
  k=min(len(x)//3,520)
  x[-k:]*=np.linspace(1,0,k)
  x[:36]*=np.linspace(0,1,36)
 wavfile.write(out/(name+'.wav'),R,(norm(x)*28500).astype('int16'))
def modal(t,f,tau=.13):
 return sum(np.sin(t*2*np.pi*f*part)*np.exp(-t*(i+1)**.45/tau)/(i+1) for i,part in enumerate([1,1.51,2.76,4.13]))
def at(t,x,s):
 y=np.zeros_like(t)
 a=int(s*R)
 y[a:]=x[:len(t)-a]
 return y
jet=source('thruster')
idle=source('reactor')
lock=source('hatch')
boots=source('boots')
save('jet',jet[2*R:7*R],True)
save('muffled',band(jet[2*R:7*R],50,540),True)
save('idle',band(idle,36,2300),True)
save('ignite',jet[:2*R]*np.exp(-time(2)*1.85))
save('vent',jet[9*R:])
save('hatch',lock[int(.22*R):int(1.31*R)])
save('latch',lock[int(1.97*R):int(3.2*R)])
t=time(5)
save('drive',osc(122+1.2*np.sin(5*t))*.33+osc(245+2*np.sin(4*t))*.15+noise(t,97,1250)+.09*osc(492+4*np.sin(3*t)),True)
save('wind',noise(t,170,4300)*(.74+.13*np.sin(6*t)+.09*np.sin(11*t)),True)
save('booster',noise(t,65,1770)+.26*osc(78+3*np.sin(12*t))+.12*osc(387+12*np.sin(t*4)),True)
save('air',noise(t,280,2900)+.06*osc(178+.6*np.sin(t)),True)
save('suit',noise(t,95,1050)*(.15+.85*np.sin(.71*t)**4),True)
save('cave',noise(t,100,480)+.05*osc(734+2*np.sin(t*4))*(.5+.5*np.sin(2*t))**10,True)
for i,f in enumerate([320,180,685,875,98,420]):
 swell=.45+.28*np.sin(t*1.8+i)+.16*np.cos(t*4.65)
 x=noise(t,f*.62,f*2.5)*swell+noise(t,670,3800)*.18
 if i in [0,3,5]: x+=.19*osc(f*3+np.sin(t*32)*110)*np.maximum(0,np.sin(t*3+i))**18
 if i==4: x+=noise(t,2200,6300)*.35*np.maximum(0,np.sin(t*33))**40
 save('biome%d'%i,x,True)
for name,lo,hi,f,d in [('grass',1200,4900,130,.075),('sand',320,2700,110,.088),('snow',650,6200,420,.12),('moss',95,1300,224,.11),('ash',360,1500,81,.12),('coral',370,3900,385,.145),('soil',195,1800,115,.065),('metal',440,4000,237,.26),('stone',280,1600,181,.19),('rubber',130,750,150,.07),('plating',650,2200,338,.18),('bark',270,1660,263,.085)]:
 for j,anchor in enumerate([1.27,3.49,6.58]):
  t=time(.38)
  clip=boots[int(R*anchor):int(R*anchor)+len(t)]
  a=norm(band(clip,lo,hi))*.44+noise(t,lo,hi)*np.exp(-t/d)
  a+=modal(t,f*(1+j*.027),d)*(.47 if name in ['metal','plating','coral','bark'] else .13)
  a+=.45*osc(116-50*t)*np.exp(-t*27)
  if name in ['snow','ash','grass','stone','sand']: a+=noise(t,1000,4800)*np.exp(-t*12)*np.sin(t*(71+11*j))**6
  a*=1-np.exp(-t*85)
  a=band(a,54,hi if name in ['metal','plating','stone','bark'] else min(3900,hi))
  a+=.54*norm(clip)*np.sin(np.pi*t/.38)**.8
  save(name+str(j),a)
for i,f in enumerate([355,564,1040,739,214,870]):
 t=time(.85)
 x=modal(t,f,[.16,.25,.44,.32,.21,.38][i])+.38*modal(t,f*2.31,.18)+2.3*noise(t,420,4900)*np.exp(-t*29)
 save('ore%d'%i,x)
 save('shatter%d'%i,sum(at(t,modal(t,f*r,.19),j*.055) for j,r in enumerate([1.32,.79,2.16,1.55]))+noise(t,700,5800)*np.exp(-t*5))
for i,(basef,syllables,vib) in enumerate([(490,2,14),(1160,4,25),(300,1,7),(825,3,8),(141,2,38),(605,4,18)]):
 for reply in range(2):
  t=time(1.45)
  x=t*0
  for j in range(syllables+reply):
   width=(.86+.17*reply)/(syllables+reply)
   u=t/width
   curve=[1+.67*np.sin(u*3.8),1.3-.66*u,.78+.5*np.sin(u*2.9),1+.39*u,.96-.26*u,1+.41*np.sin(u*5)][i]
   f=basef*curve*(1+.11*reply)*[1,1.24,.83,1.13,.91][j]*(1+(.04 if i!=4 else .19)*np.sin(6.28*vib*t))
   f*=1+.02*noise(t,30,90)
   voice=osc(f)+.31*osc(f*2.01)+.11*osc(f*3.02)+noise(t,490,3200)*(.65 if i==4 else .22)
   voice*=1+.16*noise(t,25,75)
   x+=at(t,voice*np.sin(np.pi*np.minimum(1,u))**2,j*width*1.19)
  save(('reply' if reply else 'call')+str(i),x)
t=time(1.6)
for name,f0,f1,d in [('startup',47,350,1.24),('boost',90,720,.68),('brake',510,66,.65),('scan',470,1680,.42),('relay',310,905,1.3),('jetpack',84,213,.34),('warning',810,554,.24),('click',710,420,.06),('jump',120,440,.18),('save',610,1030,.19),('warp',120,760,.84)]:
 u=t/d
 f=f0+(f1-f0)*np.minimum(u,1)**1.7
 envelope=np.sin(np.minimum(u,1)*np.pi)**.62
 x=(osc(f)*.47+osc(f*1.014)*.35+osc(f*2)*.14+noise(t,150,3100)*(.38 if name in ['scan','click','warning','save'] else 1.7))*envelope
 if name in ['boost','brake','jetpack','warp']: x+=noise(t,66,1440)*2*np.exp(-u*2)
 save(name,x[:int((d+.06)*R)])
for name,f,d,lo,hi in [('wood',158,.13,450,2600),('dirt',85,.23,150,3000),('fruit',415,.17,700,4950),('foliage',170,.65,1250,6900),('suitcloth',105,.19,1440,5400),('landing',61,.57,95,1600),('build',294,.35,250,1500),('glass',1290,.46,2200,5500),('paint',230,.29,1700,4900),('panel',539,.24,810,3200),('ice',1230,.37,1500,6800),('ventpop',135,.65,370,2600),('bubble',680,.35,280,1150)]:
 x=noise(t,lo,hi)*np.exp(-t/d)*(1+.47*np.sin(t*88))
 if name not in ['foliage','suitcloth','paint']: x+=modal(t,f,d*.43)*.58
 if name in ['landing','build','wood','fruit']: x+=.62*at(t,x,.095)
 save(name,x[:int(min(1.6,d*3.8)*R)])

# Secondary contact layers for different plant structures and wood densities.
for i,(f,rate,cut) in enumerate([(212,38,3550),(127,21,2100),(364,75,4860),(493,18,1980),(82,60,2640),(286,31,1300)]):
 t=time(.62)
 grain=noise(t,cut*.3,cut)*(np.sin(t*rate)**4+.09)*np.exp(-t*8)
 body=modal(t,f,.062+i*.008)*.6
 save('timber%d'%i,body+at(t,body,.043+.01*i)*.31+grain)
 t=time(1.32)
 flutter=noise(t,cut*.34,cut)*np.sin(np.pi*t/1.32)**2
 x=flutter*(.51+.36*np.cos(rate*t)+.08*np.sin(122*t))
 if i in [2,3,5]:
  for j in range(3):
   x+=at(t,modal(t,f*(j+1.7),.089),.28+.25*j)*.18
 if i==4: x+=noise(t,78,192)*np.sin(t*3.3)**2
 save('brush%d'%i,x)

# Transients anchor the thrust changes, with a separate bypass valve on deceleration.
t=time(1.45)
air=noise(t,500,7400)
rumble=noise(t,35,600)
save('boost',.44*osc(48+136*(1-np.exp(-t*7)))*np.exp(-t*3.7)+1.7*air*np.exp(-t*9)+1.2*rumble*np.exp(-t*1.95)+.21*osc(395-365*np.exp(-t*4.2))*np.exp(-t*2.65))
save('brake',air*np.exp(-t*6)+.66*at(t,air*np.exp(-t*7.4),.18)+.4*modal(t,97,.12)+.22*osc(223*np.exp(-t*3)+47)*np.exp(-t*5))
save('warp',rumble*np.exp(-t*2)+.25*osc(175+89*np.tanh(9*(t-.13)))*np.exp(-t*2.75)+.1*osc(542+13*np.sin(13*t))*np.exp(-t*3))
save('startup',.45*rumble*np.exp(-t*3.4)+.15*osc(62+46*np.tanh(t*4))*np.sin(np.pi*t/1.45)**2+.14*osc(344-302*np.exp(-3*t))*np.exp(-1.42*t))
save('rattle',sum(at(t,modal(t,155+18*i,.059),.123*i)*.86**i for i in range(6))+rumble*.36*np.exp(-3*t))
save('link',modal(t,632,.12)+.67*at(t,modal(t,970,.21),.115))
