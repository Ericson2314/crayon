// Added to the OpenRailwayMap UI page by serve_overlay.py, after ui.js: draws
// lirr_reroute.geojson on the UI's own map (so search, hover, click and style
// switching keep working) and hides the existing tracks listed in replaced.json.
(() => {
  // tile features are the ways cut into 10 km segments, with ids "<way id>-<segment>"
  let replaced = [];
  fetch('/crayon/replaced.json').then(r => r.json()).then(j => {
    replaced = j.ways.flatMap(w => [0, 1, 2, 3].map(k => `${w}-${k}`)); whenReady(); });

  const STATION_LAYERS = ['railway_grouped_stations', 'railway_grouped_stations_outline', 'railway_text_stations'];
  const PLATFORM_LAYERS = ['railway_platforms_polygon', 'railway_platforms_polygon_outline', 'railway_platforms_polygon_text'];
  // the kept parts of hidden tie ways are existing track, drawn with the style's own line layers
  const KEPT_LAYERS = ['railway_line_high_casing', 'railway_line_high_fill'];

  const addCrayon = () => {
    if (map.getSource('crayon')) return;
    map.addSource('crayon', {type: 'geojson', data: '/crayon/lirr_reroute.geojson'});
    map.addLayer({id: 'crayon-halo', type: 'line', source: 'crayon', filter: ['==', ['get', 'crayon'], 'track'],
      paint: {'line-color': '#0a0e16', 'line-width': 7, 'line-opacity': 0.5}});
    map.addLayer({id: 'crayon-track', type: 'line', source: 'crayon', filter: ['==', ['get', 'crayon'], 'track'],
      paint: {'line-color': '#c5ff00', 'line-width': 3}});
    // kept existing track, the station and its platforms drawn by copies of the style's own
    // layers, so they look native
    for (const id of KEPT_LAYERS) {
      const layer = map.getStyle().layers.find(l => l.id === id);
      if (!layer) continue;
      const copy = JSON.parse(JSON.stringify(layer));
      copy.id = 'crayon-' + id; copy.source = 'crayon'; delete copy['source-layer'];
      copy.filter = ['all', ['==', ['get', 'crayon'], 'kept'], ...(copy.filter ? [copy.filter] : [])];
      map.addLayer(copy, 'crayon-halo');
    }
    for (const id of PLATFORM_LAYERS) {
      const layer = map.getStyle().layers.find(l => l.id === id);
      if (!layer) continue;
      const copy = JSON.parse(JSON.stringify(layer));
      copy.id = 'crayon-' + id; copy.source = 'crayon'; delete copy['source-layer'];
      copy.filter = ['all', ['==', ['get', 'crayon'], 'platform'], ...(copy.filter ? [copy.filter] : [])];
      map.addLayer(copy);
    }
    for (const id of STATION_LAYERS) {
      const layer = map.getStyle().layers.find(l => l.id === id);
      if (!layer) continue;
      const copy = JSON.parse(JSON.stringify(layer));
      copy.id = 'crayon-' + id; copy.source = 'crayon'; delete copy['source-layer'];
      copy.filter = ['all', ['==', ['get', 'crayon'], 'station'], ...(copy.filter ? [copy.filter] : [])];
      map.addLayer(copy);
    }
  };

  // hide the replaced tracks: extra condition on every layer drawing railway lines. Which
  // layers are done is remembered here (getStyle() returns copies), and setFilter itself
  // fires styledata, so forgetting would loop forever.
  const hidden = new Set();
  map.on('style.load', () => hidden.clear());
  const hideReplaced = () => {
    if (!replaced.length) return;
    for (const layer of map.getStyle().layers) {
      if (layer['source-layer'] !== 'railway_line_high' || hidden.has(layer.id)) continue;
      const cond = ['!', ['in', ['get', 'id'], ['literal', replaced]]];
      map.setFilter(layer.id, layer.filter ? ['all', layer.filter, cond] : cond);
      hidden.add(layer.id);
    }
  };

  // map.isStyleLoaded() also waits for every remote source, so just try on each style event
  // (adding layers before the style has loaded throws, which is fine to ignore)
  const whenReady = () => { try { addCrayon(); hideReplaced(); } catch (e) { /* style not loaded yet */ } };
  map.on('style.load', whenReady);
  map.on('styledata', whenReady);
  whenReady();
})();
