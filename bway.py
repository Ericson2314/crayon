import numpy as np, cv2
from PIL import Image
from skimage.graph import route_through_array
from scipy.ndimage import distance_transform_edt
from scipy.interpolate import splprep, splev
im=np.array(Image.open('./9099.png').convert('RGB')).astype(int)
r,g,b=im[...,0],im[...,1],im[...,2]
lilac=((b>215)&(r>140)&(r<215)&(np.abs(r-g)<15)&(b-r>20)).astype(np.uint8)
lilac[:330]=0; lilac[2200:]=0
md=cv2.dilate(lilac,np.ones((9,9),np.uint8)); dt=distance_transform_edt(md)
cost=np.where(md>0,1.0/(dt+0.5)+0.02,40.0)
P,_=route_through_array(cost,(1170,600),(1470,880),fully_connected=True,geometric=True)
P=np.array(P)[:,::-1].astype(float)[::6]
tck,_=splprep([P[:,0],P[:,1]],s=len(P)*3.0,k=3); x,y=splev(np.linspace(0,1,600),tck); BW=np.stack([x,y],1)
np.save('bway.npy',BW); print(BW[0],BW[-1])
vis=np.array(Image.open('./9099.png').convert('RGB')).copy()
cv2.polylines(vis,[BW.astype(np.int32).reshape(-1,1,2)],False,(0,255,0),2)
Image.fromarray(vis).crop((500,1100,1000,1550)).save('bw.png')
