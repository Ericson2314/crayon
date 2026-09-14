"""The proposed alignment, as a railway horizontal alignment: a start point and
bearing, then tangents and curves. A curve is spiral-in, circular arc,
spiral-out (Euler spirals, so curvature ramps linearly); its radius is signed,
positive turning left, negative turning right. Lengths in metres, bearings in
degrees clockwise from north.

Edit the numbers here; export_geojson.py renders the tracks from them and
reports each curve's radius, so design speed can be checked.
"""

alignments = {
    # LIRR Main Line reroute: from the Main Line east of Woodside, north along
    # the CSX Fremont Secondary, then west into Harold interlocking.
    "lirr-main": {
        # start point and bearing: set by fit.py from the tie below
        "start": [-73.8788601, 40.7320486],
        "bearing": 296.0383,
        "tracks": 4,
        # ties: where our tracks join existing OSM tracks exactly (way id and node);
        # fit.py makes the tangent collinear with the way and end on the node,
        # test_alignment.py checks it
        "ties": {"start": {"tracks": {
            1: {"way": 247950577, "node": [-73.8788293, 40.7320964]},   # the reference: ends on this node
            2: {"way": 247950574},                                       # the others: on their way, same slope
            3: {"way": 247950569},
            4: {"way": 247950584},
        }}},
        "elements": [
            {"tangent": 200},
            {"curve": {"radius": -1500, "spiral": 200, "arc": 813}},   # onto the CSX corridor
            {"tangent": 679},
            {"curve": {"radius": 800, "spiral": 100, "arc": 399}},     # up to Broadway, onto its bearing
            {"tangent": 400},                                            # along Broadway, above the IND subway
            # TODO Harold: from here the six tracks have to be woven into Harold
            # interlocking with the Northeast Corridor and the existing Main Line /
            # Port Washington tracks; that tie-in is not designed yet.
        ],
    },
    # Port Washington connection: two tracks of its own (5 and 6, east of the
    # main four) that run beside the main line from Harold, through the
    # station, and south of it curve east onto the Port Washington branch at
    # Elmhurst Avenue. Six tracks from Harold to the divergence; Broadway is
    # wide enough for them.
    "lirr-pw": {
        "diverges_from": {
            "alignment": "lirr-main",
            "near": [-73.8935751, 40.7447774],         # where the connection leaves the main alignment
            "at": 1948.022,   # exact divergence chainage, metres (fit.py)
            "tracks": 2,                          # its own tracks, numbered after the main line's
            "side": "east",                       # beside the main line's easternmost track
            "reverse": True,
        },
        "ties": {"end": {"tracks": {
            5: {"way": 319903757, "node": [-73.8780863, 40.7417601]},   # the southern Port Washington track
            6: {"way": 827506838},                                       # the northern one
        }}},
        "elements": [
            {"curve": {"radius": 800, "spiral": 100, "arc": 1109.474}},
            {"tangent": 234.093},   # length set by fit.py so track 5 ends on the tie node
        ],
    },
}

station = {
    "name": "Jackson Heights",
    "on": "lirr-main",
    "near": [-73.8935, 40.7462],   # centre, projected onto the alignment
    "length": 240,                 # platform length, metres
    "width": 40,                   # six tracks and platforms
}

track_spacing = 3.95  # metres between track centres, as measured between the Main Line tracks (13 ft)
