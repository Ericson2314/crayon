import numpy as np, cv2
from PIL import Image
from skimage.graph import route_through_array
from scipy.ndimage import distance_transform_edt
from scipy.interpolate import splprep, splev
base=np.array(Image.open('./9099.png').convert('RGB'))
im=base.astype(int); r,g,b=im[...,0],im[...,1],im[...,2]
orange=((r>230)&(g>100)&(g<170)&(b<60)).astype(np.uint8)
brown=((r>120)&(r<190)&(g>85)&(g<140)&(b>55)&(b<115)&(r-b>45)).astype(np.uint8)
for m in (orange,brown): m[:330]=0; m[2200:]=0
def path(mask,p,q,dil=9):
    md=cv2.dilate(mask,np.ones((dil,dil),np.uint8)); dt=distance_transform_edt(md)
    cost=np.where(md>0,1.0/(dt+0.5)+0.02,40.0)
    P,_=route_through_array(cost,(p[1],p[0]),(q[1],q[0]),fully_connected=True,geometric=True)
    return np.array(P)[:,::-1].astype(float)
def spline(P,n=800,step=6,s=None):
    P=P[::step]; s=len(P)*3.0 if s is None else s
    tck,_=splprep([P[:,0],P[:,1]],s=s,k=3); x,y=splev(np.linspace(0,1,n),tck); return np.stack([x,y],1)
CSXT=spline(path(brown,(505,790),(560,2200),dil=13))
MLN=spline(path(orange,(300,1050),(1075,1925)))
PWS=spline(path(orange,(560,1500),(1000,1465)))
HAR=spline(path(orange,(5,1035),(430,1035)))   # Harold <-> junction east-west stretch
NYS=spline(path(orange,(430,1030),(505,790)))
np.savez('osm_tracks.npz',CSXT=CSXT,MLN=MLN,PWS=PWS,HAR=HAR,NYS=NYS)
vis=base.copy()
for P,c in [(CSXT,(0,255,255)),(MLN,(255,0,255)),(PWS,(0,255,0)),(HAR,(255,255,0)),(NYS,(255,255,255))]:
    cv2.polylines(vis,[P.astype(np.int32).reshape(-1,1,2)],False,c,2)
Image.fromarray(vis).crop((0,700,1080,2000)).resize((540,650)).save('osm_tr.png')
