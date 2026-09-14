from spines import *
from osm_svg import render
HALO=f'fill="none" stroke="{HALO_COLOR}" stroke-width="{HALO_WIDTH}" stroke-opacity="{HALO_OPACITY}" stroke-linecap="round" stroke-linejoin="round"'
RAIL=f'fill="none" stroke="{RAIL_COLOR}" stroke-width="{RAIL_WIDTH}" stroke-linecap="round" stroke-linejoin="round"'
s=STATION
svg=f'''<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:sodipodi="http://sodipodi.sourceforge.net/DTD/sodipodi-0.dtd" width="{W}" height="{H}" viewBox="0 0 {W} {H}">
  <defs>
    <filter id="halo" x="-5%" y="-5%" width="110%" height="110%"><feGaussianBlur stdDeviation="2.5"/></filter>
  </defs>
{render()}
  <g id="new-lirr">
    <g id="halo-layer" filter="url(#halo)">
      <use xlink:href="#lirr-main" {HALO}/>
      <use xlink:href="#lirr-pw" {HALO}/>
    </g>
    <!-- The original paths live here, styled via the group so clones don't inherit it.
         Edit these in Inkscape (style the group, not the paths), then paste the d strings back into spines.py. -->
    <g id="rails" {RAIL}>
      <path id="lirr-main" d="{MAIN_D}"/>
      <path id="lirr-pw" d="{PW_D}"/>
    </g>
    <rect id="jackson-heights-station" x="{s['x']}" y="{s['y']}" width="{s['w']}" height="{s['h']}" rx="3" fill="#ffffff" stroke="{RAIL_COLOR}" stroke-width="2"
          transform="rotate({s['angle']})"/>
  </g>
</svg>'''
open('./lirr_reroute.svg','w').write(svg)
print(len(svg)//1024,'KB')
