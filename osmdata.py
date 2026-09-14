"""Access to the OpenStreetMap railway data in osm_rail.json, in the local metre
frame of export_geojson.py."""
import json, math

_data = json.load(open("osm_rail.json"))
ways = {el["id"]: el for el in _data["elements"] if el["type"] == "way"}

def way_nodes(way_id):
    return [(p["lon"], p["lat"]) for p in ways[way_id]["geometry"]]

def node_index(way_id, node):
    """index of the way node closest to `node` (lon, lat); must be within 1 m"""
    pts = way_nodes(way_id)
    i = min(range(len(pts)), key=lambda k: math.dist(pts[k], node))
    if math.dist(pts[i], node) > 1e-5: raise ValueError(f"node {node} is not on way {way_id}")
    return i

def segment_bearing(to_xy, a, b):
    ax, ay = to_xy(*a); bx, by = to_xy(*b)
    return math.degrees(math.atan2(bx - ax, by - ay)) % 360
