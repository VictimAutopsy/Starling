"""Verify audio coverage and render one sweep of six wildlife and surface palettes."""
import hashlib
from pathlib import Path
from scipy.io import wavfile
import numpy as np
folder=Path(__file__).resolve().parents[1]/'audio'
clips={}
hashes=set()
for path in sorted(folder.glob('*.wav')):
    rate,frames=wavfile.read(path)
    assert rate==24000 and frames.ndim==1
    digest=hashlib.sha256(frames.tobytes()).digest()
    assert digest not in hashes, path
    hashes.add(digest)
    assert np.abs(frames.astype(float)).max()<32767
    clips[path.stem]=frames/32768.
for material in 'grass sand snow moss ash coral soil metal stone rubber plating bark'.split():
    for i in range(3): assert material+str(i) in clips
for index in range(6):
    for k in ['call','reply','ore','shatter','brush','timber','biome']: assert k+str(index) in clips
print(len(clips),'unique mono effects verified')
result=np.zeros((rate*24,2))
for i,kind in enumerate('grass sand snow moss ash coral'.split()):
    def add(name,t,level,pan=0):
        a=clips[name]
        lo=int((i*4+t)*rate)
        end=min(len(result),lo+len(a),rate*4*(i+1))
        s=a[:end-lo].copy()
        s[-240:]*=np.linspace(1,0,240)
        result[lo:end]+=level*s[:,None]*[1-pan,1+pan]
    add('biome'+str(i),0,.105)
    add(kind+'0',.03,.38,-.12)
    add(kind+'1',.33,.38,.12)
    add('call'+str(i),.65,.35,-.28)
    add('reply'+str(i),1.93,.32,.28)
    add('ore'+str(i),3.25,.44)
    add('shatter'+str(i),3.56,.32)
wavfile.write('/tmp/wildlife-reel.wav',rate,(result*29000/np.abs(result).max()).astype(np.int16))
