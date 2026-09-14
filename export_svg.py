import numpy as np, cv2, base64, io
from PIL import Image
exec(open('osm_design2.py').read().split("SS=3;")[0])   # reuse geometry setup (base with UI fill, curves)
Y0=340; Y1=2095
# --- helpers ---------------------------------------------------------------
def rdp(pts,eps):
    if len(pts)<3: return pts
    a,b=pts[0],pts[-1]; ab=b-a; n=np.linalg.norm(ab)
    d=np.abs(np.cross(ab,pts-a))/n if n>0 else np.linalg.norm(pts-a,axis=1)
    i=np.argmax(d)
    if d[i]>eps: return np.vstack([rdp(pts[:i+1],eps)[:-1],rdp(pts[i:],eps)])
    return np.array([a,b])
def catmull_path(P,tension=0.5):
    """smooth cubic bezier path through points P (x,y) using Catmull-Rom"""
    P=np.asarray(P,float); n=len(P); out=[]
    for i in range(n-1):
        p0=P[max(i-1,0)]; p1=P[i]; p2=P[i+1]; p3=P[min(i+2,n-1)]
        c1=p1+(p2-p0)*tension/3; c2=p2-(p3-p1)*tension/3
        out.append((c1,c2,p2))
    return out
def fmt(p): return f"{p[0]-0:.1f},{p[1]-Y0:.1f}"
class PathBuilder:
    def __init__(s,start): s.d=[f"M {fmt(start)}"]; s.cur=np.array(start,float)
    def poly(s,pts,eps=2.0):
        pts=np.vstack([s.cur,pts]); pts=rdp(pts,eps)
        for c1,c2,p in catmull_path(pts): s.d.append(f"C {fmt(c1)} {fmt(c2)} {fmt(p)}")
        s.cur=pts[-1]
    def bezier(s,p0,t0,p3,t3,h0,h3):
        c1=p0+t0*h0; c2=p3-t3*h3
        s.d.append(f"C {fmt(c1)} {fmt(c2)} {fmt(p3)}"); s.cur=np.array(p3,float)
    def __str__(s): return " ".join(s.d)
# --- rebuild the three lines as editable paths ------------------------------
# NORTH: Main line -> elevated over CSXT -> Broadway -> Harold
pb=PathBuilder(mln[0]); pb.poly(seg(MLN,x0=830,x1=1080)[::-1]); pb.bezier(m0,v0,m3,v3,140,130)
pb.poly(elev); pb.bezier(p0,t0,p3,t3,80,75); pb.poly(seg(BW,x0=505,x1=520)); pb.bezier(b0,g0,b3,g3,95,95); pb.poly(seg(HAR,x0=150,x1=330)[::-1])
north_d=str(pb)
# PW branch
pb=PathBuilder(pw[0]); pb.poly(seg(PWS,x0=850,x1=1000)[::-1]); pb.bezier(q0,u0,q3,u3,135,115)
pw_d=str(pb)
# station
ang=np.degrees(np.arctan2(sd[1],sd[0]))
# base image
buf=io.BytesIO(); Image.fromarray(base).crop((0,Y0,1080,Y1)).save(buf,'PNG'); b64=base64.b64encode(buf.getvalue()).decode()
W,H=1080,Y1-Y0
svg=f'''<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="{W}" height="{H}" viewBox="0 0 {W} {H}">
  <defs>
    <filter id="halo" x="-5%" y="-5%" width="110%" height="110%"><feGaussianBlur stdDeviation="2.5"/></filter>
  </defs>
  <image id="base-map" width="{W}" height="{H}" xlink:href="data:image/png;base64,{b64}"/>
  <g id="new-lirr">
    <g id="halo-layer" filter="url(#halo)">
      <use xlink:href="#lirr-main" fill="none" stroke="#0a0e16" stroke-width="16" stroke-opacity="0.6" stroke-linecap="round" stroke-linejoin="round"/>
      <use xlink:href="#lirr-pw" fill="none" stroke="#0a0e16" stroke-width="16" stroke-opacity="0.6" stroke-linecap="round" stroke-linejoin="round"/>
    </g>
    <g id="ticks">
      <use xlink:href="#lirr-main" fill="none" stroke="#3ddc84" stroke-width="20" stroke-dasharray="3 21"/>
      <use xlink:href="#lirr-pw" fill="none" stroke="#3ddc84" stroke-width="20" stroke-dasharray="3 21"/>
    </g>
    <!-- The original paths live here, styled via the group so clones don't inherit it. Edit these in Inkscape. -->
    <g id="rails" fill="none" stroke="#3ddc84" stroke-width="7" stroke-linecap="round" stroke-linejoin="round">
      <path id="lirr-main" d="{north_d}"/>
      <path id="lirr-pw" d="{pw_d}"/>
    </g>
    <rect id="jackson-heights-station" x="{st[0]-15:.1f}" y="{st[1]-Y0-45:.1f}" width="30" height="90" rx="3" fill="#ffffff" stroke="#3ddc84" stroke-width="2"
          transform="rotate({ang-90:.1f} {st[0]:.1f} {st[1]-Y0:.1f})"/>
  </g>
</svg>'''
open('./lirr_reroute.svg','w').write(svg)
print(len(svg)//1024,'KB'); print('north nodes',north_d.count('C'),'pw nodes',pw_d.count('C'))
