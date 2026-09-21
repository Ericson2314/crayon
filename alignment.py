"""The proposed alignment, as a railway horizontal alignment: a start point and
bearing, then tangents and curves. A curve is spiral-in, circular arc,
spiral-out (Euler spirals, so curvature ramps linearly); its radius is signed,
positive turning left, negative turning right. Lengths in metres, bearings in
degrees clockwise from north.

The design: what is chosen. Numbers that follow from it (where the ties put the
start, the curve arcs and tangent lengths that land on them, the divergence
chainage) are marked "fit" and solved by fit.py into fit.json; crayon.py merges
the two. export.py renders the tracks and reports each curve's radius.
"""

alignments = {
    # LIRR Main Line reroute: from the Main Line east of Woodside, north along
    # the CSX Fremont Secondary, then west into Harold interlocking.
    "lirr-main": {
        "start": "fit",      # point and bearing: from the start tie below
        "bearing": "fit",
        "tracks": 4,
        # ties: where our tracks join existing OSM tracks exactly (way id and node);
        # fit.py makes the tangent collinear with the way and end on the node,
        # test_alignment.py checks it
        # At Sunnyside Junction the existing six tracks are not a parallel band but the
        # fan of the junction's switches, so only the reference track is exact; the
        # others are reported (the throat is rebuilt to receive a parallel band).
        # Each track has its own tie: the band's final straight ends where the reference
        # track (4) meets the existing southern Main Line track at the 48th Street bridge;
        # the other tracks leave the band there on tails (a curve and a tangent, solved by
        # export_geojson.py) onto their own tracks, the north pair further railroad-west
        # where the existing tracks have straightened. That set of tails is the ladder.
        "ties": {"end": {"tracks": {
            4: {"way": 339978534, "node": [-73.9151686, 40.7504217]},  # the reference: onto the MOW track at the bridge, which continues west as Grand Central Branch track D (terminal track 8 joins it; the bridge's bit of ML 4 goes)
            3: {"way": 1024878686, "node": [-73.9151521, 40.7505198], "tail": True},
            2: {"way": 1024878683, "node": [-73.9158936, 40.7506006], "tail": True},
            1: {"way": 1024878682, "node": [-73.9159036, 40.7506387], "tail": True},
            # the Port Washington pair onto the existing Port Washington routes across the
            # bridges: track "2" north of everything, track "6" between the Main Line tracks,
            # which track 5 reaches by crossing them at grade as the throat does today
            # leaves the band early, crosses the southern NEC track and runs beside the
            # northernmost one (the node's own spacing from it) into the throat
            6: {"way": 46746199, "node": [-73.9151079, 40.7508255], "tail": True, "leave": 640,
                "beside": [127843346, 220546623, 46746219, 1024906295, 46746216]},
            # likewise the southern one beside the southern NEC track, crossing nothing
            5: {"way": 46746194, "node": [-73.9151446, 40.7505862], "tail": True, "leave": 640,
                "beside": [110299707, 220546624, 46746215, 1024878684, 46746214]},
        }}, "start": {"tracks": {
            1: {"way": 247950577, "node": [-73.8788293, 40.7320964]},   # the reference: ends on this node
            2: {"way": 247950574},                                       # the others: on their way, same slope
            3: {"way": 247950569},
            4: {"way": 247950584},
        }}},
        "elements": [
            {"tangent": "fit"},
            {"curve": {"radius": -1500, "spiral": 200, "arc": "fit"}},   # onto the IBX/CSX corridor (fit: four tracks centred over the CSX track, parallel)
            {"tangent": "fit"},                                          # over the IBX, through the Port Washington divergence
            {"curve": {"radius": 2500, "spiral": 100, "arc": "fit"}},    # the gentle bend west onto the BQE once the six tracks are together (fit: arc = skew)
            {"tangent": "fit"},                                          # through the station (fit: band centred over BQE+IBX, straight past the platform)
            # From the station tangent: a curve up onto Broadway's line (above the IND
            # subway), a straight along it, then a curve down the wedge between the NEC's
            # Hell Gate approach and the existing LIRR tracks into Sunnyside Junction, onto
            # the existing six tracks where they cross onto the Harold bridges, so Harold
            # interlocking itself stays as it is. fit.py lengthens the station tangent so
            # the first curve lands on the IND line, solves the Broadway straight so the
            # second curve lands on the junction tie, and the final tangent to the node.
            {"curve": {"radius": "fit", "spiral": 100, "arc": "fit"}},   # up to Broadway (fit: arc from the bearings; radius 348 m or gentler, as the line allows)
            {"tangent": "fit"},                                          # along Broadway, above the IND subway
            {"curve": {"radius": 600, "spiral": 100, "arc": "fit"}},     # down into the junction (fit: arc from the bearings, and the turn's sign)
            {"tangent": "fit"},                                          # onto the existing tracks (fit: length to the tie)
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
            "at": "fit",                          # exact divergence chainage, metres
            "tracks": 2,                          # its own tracks, numbered after the main line's
            "side": "east",                       # beside the main line's easternmost track
            "reverse": True,
        },
        "ties": {"end": {"tracks": {
            # onto the existing Port Washington straight where the curve ends, so no new
            # tangent duplicates it; the tie ways run on west of these nodes and are hidden,
            # their kept parts redrawn (see `kept` in export_geojson.py)
            5: {"way": 319903753, "node": [-73.8836556, 40.7400978]},   # the southern Port Washington track
            6: {"way": 49175604},                                        # the northern one: on its way, same slope
        }}},
        "elements": [
            {"curve": {"radius": "fit", "spiral": 100, "arc": "fit"}},   # fit: radius and arc so track 5 ends on the tie node
            {"tangent": 30},   # a short tangent onto the existing straight
        ],
    },
}

station = {
    "name": "Jackson Heights",
    "on": "lirr-main",
    "near": [-73.8927, 40.7466],   # centre: where the alignment crosses the 7 train at Roosevelt Avenue
    "length": 310,                 # platform length, metres (Woodside's: 12 cars)
    # Platforms in Woodside's pattern: a side platform outside the outermost Main
    # Line track, an island between the innermost Main Line track and the inner
    # Port Washington track (the Port Washington pair moves over to make room,
    # with tapers before and after), a side platform outside the outer Port
    # Washington track; the middle two Main Line tracks are express, no platform.
    # Widths as measured at Woodside; "outside"/"between" name our track numbers.
    "platforms": [
        {"ref": "A", "outside": 4, "width": 3.7},
        {"ref": "B", "between": [1, 5], "width": 5.0},
        {"ref": "C", "outside": 6, "width": 6.0},
    ],
    "edge_gap": 1.6,               # platform edge to track centreline, metres
    "taper": 250,                  # metres over which tracks move to their station spacing (all the run from the divergence)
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

# Loose pieces of new track that are not part of an alignment: fix-ups in the
# existing throat. Each is drawn as proposed track, either along an existing OSM
# way's nodes (an upgraded alignment) or as a short polyline of lon/lat points.
extras = [
    # New ML 4 carries straight on from the MOW tie and splits 40 m past it (the new Y, in
    # place of the old one at switch 6198 which faced the other way), each leg on its own
    # gentle curve: onto D (landing where D's way begins) and onto terminal track 8 near
    # 30th Avenue. The old spur, D and 8 east of those landings go.
    {"name": "the Y: onto Grand Central Branch track D",
     "join": {"from_way": 339978534, "from_node": [-73.9151686, 40.7504217], "reverse": True, "after": 40,
              "to_way": 247955456, "to_node": [-73.9194381, 40.7497021]}},
    {"name": "the Y: onto terminal track 8",
     "join": {"from_way": 339978534, "from_node": [-73.9151686, 40.7504217], "reverse": True, "after": 40,
              "to_way": 565313987, "to_node": [-73.9200507, 40.7494873]}},
]

track_spacing = 3.95  # metres between track centres, as measured between the Main Line tracks (13 ft)
