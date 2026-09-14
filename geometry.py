"""Horizontal alignment geometry: integrates curvature along tangents and
spiral-arc-spiral curves into a polyline of local east/north metres."""
import math

STEP = 2.0   # metres between output points

def curvature_profile(elements):
    """-> list of (length, kappa_start, kappa_end) pieces; kappa = 1/R, left positive"""
    pieces = []
    for el in elements:
        if "tangent" in el:
            pieces.append((el["tangent"], 0.0, 0.0))
        else:
            c = el["curve"]; k = 1.0 / c["radius"]; ls = c.get("spiral", 0)
            if ls: pieces.append((ls, 0.0, k))
            if c["arc"] > 0: pieces.append((c["arc"], k, k))
            if ls: pieces.append((ls, k, 0.0))
    return pieces

def trace(start_xy, bearing_deg, elements):
    """-> list of (x, y, bearing_deg, kappa) every STEP metres, plus the end"""
    x, y = start_xy
    theta = math.radians(90 - bearing_deg)      # math angle: east = 0, counter-clockwise
    out = [(x, y, bearing_deg, 0.0)]
    for length, k0, k1 in curvature_profile(elements):
        n = max(1, int(math.ceil(length / STEP)))
        h = length / n
        for i in range(n):
            s0, s1 = i * h, (i + 1) * h
            ka = k0 + (k1 - k0) * (s0 / length)
            kb = k0 + (k1 - k0) * (s1 / length)
            km = (ka + kb) / 2
            theta_mid = theta + km * h / 2
            x += h * math.cos(theta_mid); y += h * math.sin(theta_mid)
            theta += km * h
            out.append((x, y, (90 - math.degrees(theta)) % 360, kb))
    return out

def offset(points, d):
    """polyline parallel to the traced centreline at signed distance d (left positive)"""
    res = []
    for x, y, bearing, _ in points:
        theta = math.radians(90 - bearing)
        res.append((x - d * math.sin(theta), y + d * math.cos(theta)))
    return res

def chainage_of(points, xy):
    """chainage (metres) and index of the traced point nearest to xy"""
    i = min(range(len(points)), key=lambda k: math.dist(points[k][:2], xy))
    return i * STEP, i

def min_radius(elements):
    return min((abs(el["curve"]["radius"]) for el in elements if "curve" in el), default=float("inf"))

def point_at(points, s):
    """(x, y, bearing) at exact chainage s, interpolated between traced points"""
    s = max(0.0, min(s, (len(points) - 1) * STEP))
    i = min(int(s / STEP), len(points) - 2); f = s / STEP - i
    (x0, y0, b0, _), (x1, y1, b1, _) = points[i], points[i + 1]
    db = (b1 - b0 + 180) % 360 - 180
    return x0 + f * (x1 - x0), y0 + f * (y1 - y0), (b0 + f * db) % 360
