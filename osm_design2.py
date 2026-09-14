import numpy as np, cv2
from PIL import Image
from spines import *
base=np.array(Image.open('./9099.png').convert('RGB'))
fill=np.array(Image.open('./9103.png').convert('RGB'))
DX,DY=-293,-521
for (x0,y0,x1,y1) in [(905,365,1050,660),(905,1735,1055,1895),(870,1890,1060,2080),(20,160,130,270)]:
    sx0,sy0,sx1,sy1=x0+DX,y0+DY,x1+DX,y1+DY
    if sx0>=0 and sy0>=340 and sx1<=1080 and sy1<=2090:
        base[y0:y1,x0:x1]=fill[sy0:sy1,sx0:sx1]
    else:
        base[y0:y1,x0:x1]=(36,47,62)

if __name__=='__main__':
    # geometry comes from the hand-drawn spines (SVG frame) -> shift into the 9099.png frame
    def img(pts): return np.array(pts,float)+[0,Y0]
    SS=3; H,W=base.shape[:2]; layer=np.zeros((H*SS,W*SS,4),np.uint8)
    COL=hex_rgb(RAIL_COLOR); LW=RAIL_WIDTH*SS
    for d in SPINES.values():
        c=img(flatten(d))
        cv2.polylines(layer,[(c*SS).astype(np.int32).reshape(-1,1,2)],False,(*COL,255),LW,cv2.LINE_AA)
        for q in (c[0],c[-1]): cv2.circle(layer,tuple((q*SS).astype(int)),LW//2,(*COL,255),-1,cv2.LINE_AA)
    box=(img(station_box())*SS).astype(np.int32)
    cv2.fillPoly(layer,[box],(255,255,255,255),cv2.LINE_AA); cv2.polylines(layer,[box],True,(*COL,255),2*SS,cv2.LINE_AA)
    al=layer[:,:,3]
    k=(HALO_WIDTH-RAIL_WIDTH)*SS
    halo=cv2.GaussianBlur(cv2.dilate(al,np.ones((k,k),np.uint8)),(0,0),2.5*SS)
    ls=cv2.resize(layer,(W,H),interpolation=cv2.INTER_AREA); hs=cv2.resize(halo,(W,H),interpolation=cv2.INTER_AREA).astype(float)/255*HALO_OPACITY
    out=base.astype(float); out=out*(1-hs[...,None])+np.array(hex_rgb(HALO_COLOR))*hs[...,None]
    a=ls[:,:,3:4].astype(float)/255; out=out*(1-a)+ls[:,:,:3].astype(float)*a
    out=out.clip(0,255).astype(np.uint8)
    # crop off status/search bar and ad
    Image.fromarray(out).crop((0,Y0,1080,Y1)).save('./lirr_reroute_osm.png')
