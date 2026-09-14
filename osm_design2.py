import numpy as np, cv2
from PIL import Image
base=np.array(Image.open('./9099.png').convert('RGB'))
fill=np.array(Image.open('./9103.png').convert('RGB'))
DX,DY=-293,-521
for (x0,y0,x1,y1) in [(905,365,1050,660),(905,1735,1055,1895),(870,1890,1060,2080),(20,160,130,270)]:
    sx0,sy0,sx1,sy1=x0+DX,y0+DY,x1+DX,y1+DY
    if sx0>=0 and sy0>=340 and sx1<=1080 and sy1<=2090:
        base[y0:y1,x0:x1]=fill[sy0:sy1,sx0:sx1]
    else:
        base[y0:y1,x0:x1]=(36,47,62)
T=np.load('osm_tracks.npz'); CSXT,MLN,PWS,HAR=T['CSXT'],T['MLN'],T['PWS'],T['HAR']
BW=np.load('bway_nw.npy')
def arc(c): return np.r_[0,np.cumsum(np.linalg.norm(np.diff(c,axis=0),axis=1))]
def at(c,x=None,y=None,rev=False):
    i=np.argmin(np.abs(c[:,0]-x)) if x is not None else np.argmin(np.abs(c[:,1]-y))
    t=c[min(i+4,len(c)-1)]-c[max(i-4,0)]; t/=np.linalg.norm(t); return c[i],(-t if rev else t)
def offset(c,d):
    t=np.gradient(c,axis=0); t/=np.linalg.norm(t,axis=1)[:,None]; n=np.stack([-t[:,1],t[:,0]],1); return c+n*d
def bez(p0,t0,p3,t3,h0,h3,n=250):
    p1=p0+t0*h0; p2=p3-t3*h3; u=np.linspace(0,1,n)[:,None]
    return (1-u)**3*p0+3*(1-u)**2*u*p1+3*(1-u)*u**2*p2+u**3*p3
def seg(c,y0=-1e9,y1=1e9,x0=-1e9,x1=1e9):
    m=(c[:,1]>=y0)&(c[:,1]<=y1)&(c[:,0]>=x0)&(c[:,0]<=x1); return c[m]
ROW=offset(CSXT,-7)
Y_TOP,Y_PWS,Y_MLN=1255,1330,1600
elev=seg(ROW,y0=Y_TOP,y1=Y_MLN)[::-1]
# north of the station: bend onto Broadway (NW), follow it, then bend onto the Hell Gate/Harold tracks
p0,t0=at(ROW,y=Y_TOP,rev=True); p3,t3=at(BW,x=520)   # BW runs SE->NW already
b0,g0=at(BW,x=505); b3,g3=at(HAR,x=330,rev=True)
north=np.vstack([elev,bez(p0,t0,p3,t3,80,75),seg(BW,x0=505,x1=520),bez(b0,g0,b3,g3,95,95),seg(HAR,x0=150,x1=330)[::-1]])
# PW branch: from the east heading west, curve north onto the elevated (south of Broadway)
q0,u0=at(PWS,x=850,rev=True); q3,u3=at(ROW,y=Y_PWS,rev=True)
pw=np.vstack([seg(PWS,x0=850,x1=1000)[::-1],bez(q0,u0,q3,u3,135,115)])
m0,v0=at(MLN,x=830,rev=True); m3,v3=at(ROW,y=Y_MLN,rev=True)
mln=np.vstack([seg(MLN,x0=830,x1=1080)[::-1],bez(m0,v0,m3,v3,140,130)])
st,sd=at(CSXT,y=1278)

SS=3; H,W=base.shape[:2]; layer=np.zeros((H*SS,W*SS,4),np.uint8)
COL=(61,220,132); LW=7*SS; TL=20*SS; TW=3*SS; GAP=24*SS
def rail(c,off=0):
    cv2.polylines(layer,[(c*SS).astype(np.int32).reshape(-1,1,2)],False,(*COL,255),LW,cv2.LINE_AA)
    cs=c*SS; dd=arc(cs); t=np.arange(0,dd[-1],1.0)
    p=np.stack([np.interp(t,dd,cs[:,0]),np.interp(t,dd,cs[:,1])],1)
    for s in np.arange(off%GAP,dd[-1]-4,GAP):
        i=int(s)
        if i<3: continue
        tg=p[i+3]-p[i-3]; tg/=np.linalg.norm(tg)+1e-9; nr=np.array([-tg[1],tg[0]])
        cv2.line(layer,tuple((p[i]+nr*TL/2).astype(int)),tuple((p[i]-nr*TL/2).astype(int)),(*COL,255),TW,cv2.LINE_AA)
    for q in (c[0],c[-1]): cv2.circle(layer,tuple((q*SS).astype(int)),LW//2,(*COL,255),-1,cv2.LINE_AA)
rail(north); rail(pw,off=9*SS); rail(mln,off=15*SS)
ang=np.degrees(np.arctan2(sd[1],sd[0]))
box=cv2.boxPoints(((float(st[0]*SS),float(st[1]*SS)),(90*SS,30*SS),ang)).astype(np.int32)
cv2.fillPoly(layer,[box],(255,255,255,255),cv2.LINE_AA); cv2.polylines(layer,[box],True,(*COL,255),2*SS,cv2.LINE_AA)
al=layer[:,:,3]
halo=cv2.GaussianBlur(cv2.dilate(al,np.ones((5*SS,5*SS),np.uint8)),(0,0),2*SS)
ls=cv2.resize(layer,(W,H),interpolation=cv2.INTER_AREA); hs=cv2.resize(halo,(W,H),interpolation=cv2.INTER_AREA).astype(float)/255*0.6
out=base.astype(float); out=out*(1-hs[...,None])+np.array([10,14,22])*hs[...,None]
a=ls[:,:,3:4].astype(float)/255; out=out*(1-a)+ls[:,:,:3].astype(float)*a
out=out.clip(0,255).astype(np.uint8)
# remove UI buttons by inpainting, then crop off status/search bar and ad
Image.fromarray(out).crop((0,340,1080,2095)).save('./lirr_reroute_osm.png')
