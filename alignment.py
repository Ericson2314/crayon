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
            {"tangent": 170.377},
            {"curve": {"radius": -1500, "spiral": 200, "arc": 814.885}},   # onto the IBX/CSX corridor (fit.py: four tracks centred over the CSX track, parallel)
            {"tangent": 278.930},                                          # over the IBX, through the Port Washington divergence (fit.py)
            {"curve": {"radius": 2500, "spiral": 100, "arc": 133.264}},    # the gentle bend west onto the BQE once the six tracks are together (fit.py: arc = skew)
            {"tangent": 280.000},                                          # through the station (fit.py: band centred over BQE+IBX, straight past the platform)
            {"curve": {"radius": 597.410, "spiral": 100, "arc": 219.016}},     # up to Broadway, onto its bearing (fit.py: radius and arc)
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
            "at": 1664.947,   # exact divergence chainage, metres (fit.py)
            "tracks": 2,                          # its own tracks, numbered after the main line's
            "side": "east",                       # beside the main line's easternmost track
            "reverse": True,
        },
        "ties": {"end": {"tracks": {
            5: {"way": 319903757, "node": [-73.8780863, 40.7417601]},   # the southern Port Washington track
            6: {"way": 827506838},                                       # the northern one
        }}},
        "elements": [
            {"curve": {"radius": 500, "spiral": 100, "arc": 652.523}},
            {"tangent": 501.894},   # length set by fit.py so track 5 ends on the tie node
        ],
    },
}

station = {
    "name": "Jackson Heights",
    "on": "lirr-main",
    "near": [-73.8927, 40.7466],   # centre: where the alignment crosses the 7 train at Roosevelt Avenue
    "length": 240,                 # platform length, metres
    "width": 40,                   # six tracks and platforms
    # The station sits on straight track, elevated over the existing right of way:
    # the CSX Fremont Secondary (future IBX) and the BQE beside it (to be demolished).
    # South of the Port Washington divergence the four tracks run centred over the
    # CSX track; once the six tracks are together they bend west (by whatever angle
    # centres the six-track band over the combined corridor at the station, which
    # also makes the curve onto Broadway gentler). fit.py does all of that
    # and keeps the tangent straight past the platform ends by `tangent_margin`.
    "over": {"way": 1418821475, "road": "Brooklyn-Queens Expressway", "tracks": 6},
    "bend_after_divergence": 0,     # metres north of the divergence before the bend starts
    # the bend's angle (the station's skew) is whatever centres the band: fit.py reports it
    "tangent_margin": 20,
}

track_spacing = 3.95  # metres between track centres, as measured between the Main Line tracks (13 ft)
