"""Generate periodic albedo, tangent normals and perceptual roughness for Starling."""
import numpy as np
from scipy.ndimage import gaussian_filter, map_coordinates
from PIL import Image
rng=np.random.default_rng(6687)
N=512
y,x=np.indices((N,N)).astype(float)
def grain(s,stretch=1):
    v=gaussian_filter(rng.standard_normal((N,N)),(s*stretch,s),mode='wrap')
    return v/v.std()
def warped(field,u,v):
    return map_coordinates(field,[v,u],mode='grid-wrap',order=1)
def save(name,a):
    Image.fromarray(np.clip(a,0,255).astype('uint8')).save(name+'.png')
def palette(name,h,albedo,roughness,k):
    a,b=[(np.roll(h,1,i)-np.roll(h,-1,i))*k for i in (1,0)]
    n=np.stack([a,b,np.ones_like(a)],-1)
    save(name+'_normal',127.5*(1+n/np.linalg.norm(n,axis=2,keepdims=True)))
    save(name+'_color',albedo)
    save(name+'_rough',roughness)
fine=grain(.45)
mid=grain(2)
big=grain(19)
weave=np.sin(x*np.pi/2)*np.sin(y*np.pi/2)
h=.29*fine+.56*mid+.19*weave+.2*big
palette('felt',h,238+6*h+4*big,221+12*h,.24)
h=grain(.8)+.15*big
palette('paint',h,246+1.6*h+1.3*big,192+9*h+9*grain(7),.038)
v=grain(13,3)
h=np.sin((x+v*4+mid*.19)*np.pi/8)*.43+.21*grain(1,6)+.8*grain(7,4)
groove=np.maximum(0,-h-.5)
palette('bark',h,225+h*16-groove*25,203+7*h,.37)
h=.53*mid+.27*fine+.66*grain(10)+big*.51
palette('visual/soil',h,227+9*h+6*grain(34),211+14*h,.22)
h=grain(.55,9)
palette('visual/alloy',h,234+4*h,172+23*h+6*big,.082)
h=np.abs(grain(8))*.7+grain(3)*.26+grain(26)
palette('visual/rock',h,209+15*h,207+18*h,.62)
# Three independent tileable fields for sky direction sampling.
dust=sum(grain(s)*s**.43 for s in [1,2,4,8,16,36])
save('visual/cosmos',np.stack([125+28*dust/dust.std(),127+37*grain(29),120+25*grain(8)],-1))
