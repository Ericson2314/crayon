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
        # At Sunnyside Junction the existing six tracks are not a parallel band but the
        # fan of the junction's switches, so only the reference track is exact; the
        # others are reported (the throat is rebuilt to receive a parallel band).
        "ties": {"end": {"tracks": {
            # where the existing tracks cross onto the Harold bridges at 48th Street
            4: {"way": 339978548, "node": [-73.9151695, 40.7503815]},  # the reference: the southern Main Line track
            3: {"way": 1024878686, "report_only": True},
            2: {"way": 46746230, "report_only": True},
            1: {"way": 339978555, "report_only": True},
            5: {"way": 46746194, "report_only": True},                  # the Port Washington pair is interleaved here
            6: {"way": 46746199, "report_only": True},
        }}, "start": {"tracks": {
            1: {"way": 247950577, "node": [-73.8788293, 40.7320964]},   # the reference: ends on this node
            2: {"way": 247950574},                                       # the others: on their way, same slope
            3: {"way": 247950569},
            4: {"way": 247950584},
        }}},
        "elements": [
            {"tangent": 170.377},
            {"curve": {"radius": -1500, "spiral": 200, "arc": 814.885}},   # onto the IBX/CSX corridor (fit.py: four tracks centred over the CSX track, parallel)
            {"tangent": 278.960},                                          # over the IBX, through the Port Washington divergence (fit.py)
            {"curve": {"radius": 2500, "spiral": 100, "arc": 133.267}},    # the gentle bend west onto the BQE once the six tracks are together (fit.py: arc = skew)
            {"tangent": 280.000},                                          # through the station (fit.py: band centred over BQE+IBX, straight past the platform)
            # From the station tangent one left-hand curve into Sunnyside Junction: off the
            # corridor, over Broadway above the IND subway, and down the wedge between the
            # NEC's Hell Gate approach and the existing LIRR tracks, onto those six tracks
            # (four Main Line, two Port Washington) where they enter Harold, so Harold
            # interlocking itself stays as it is. fit.py solves the radius (the arc follows
            # from the bearings) so the line lands on the tie, and the final tangent's length.
            {"curve": {"radius": 895.351, "spiral": 150, "arc": 972.549}},     # into the junction (fit.py: radius and arc)
            {"tangent": 601.025},                                          # onto the existing tracks (fit.py: length to the tie)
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
            "at": 1664.917,   # exact divergence chainage, metres (fit.py)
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
