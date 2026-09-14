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
        "start": [-73.878712, 40.731969],   # lon, lat on the Main Line
        "bearing": 296.3,
        "tracks": 4,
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
            "near": [-73.893466, 40.74495],         # where the connection leaves the main alignment
            "tracks": 2,                          # its own tracks, numbered after the main line's
            "side": "east",                       # beside the main line's easternmost track
            "reverse": True,
        },
        "elements": [
            {"curve": {"radius": 800, "spiral": 100, "arc": 1095}},
            {"tangent": 200},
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

track_spacing = 4.5   # metres between track centres
