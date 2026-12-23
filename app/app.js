var BREAKS = [0, 5000, 10000, 20000, 40000];
var RAMP = ['#fee5d9', '#fcae91', '#fb6a4a', '#de2d26', '#a50f15'];

function colorFor(density) {
  var d = Number(density);
  if (density === null || density === undefined || !isFinite(d)) {
    return '#cccccc';
  }
  var i = BREAKS.length - 1;
  while (i > 0 && d < BREAKS[i]) {
    i = i - 1;
  }
  return RAMP[i];
}

function fmt(value) {
  var n = Number(value);
  if (value === null || value === undefined || !isFinite(n)) {
    return 'no data';
  }
  return n.toLocaleString('en-US', { maximumFractionDigits: 0 });
}

function styleFor(feature) {
  var p = (feature && feature.properties) || {};
  return {
    fillColor: colorFor(p.popn_per_km2),
    fillOpacity: 0.75,
    color: '#ffffff',
    weight: 1
  };
}

function popupHtml(feature) {
  var p = (feature && feature.properties) || {};
  return '<b>' + (p.name || 'Unnamed') + '</b><br>' +
    (p.boroname || 'Unknown borough') + '<br>' +
    'Population: ' + fmt(p.popn) + '<br>' +
    'Density: ' + fmt(p.popn_per_km2) + ' per km2';
}

var map = L.map('map').setView([40.7128, -74.0060], 11);

L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
  maxZoom: 19,
  attribution: '&copy; OpenStreetMap contributors'
}).addTo(map);

fetch('neighborhoods.geojson')
  .then(function (response) {
    if (!response.ok) {
      throw new Error('HTTP ' + response.status + ' for neighborhoods.geojson');
    }
    return response.json();
  })
  .then(function (data) {
    var layer = L.geoJSON(data, {
      style: styleFor,
      onEachFeature: function (feature, lyr) {
        lyr.bindPopup(popupHtml(feature));
      }
    }).addTo(map);
    var b = layer.getBounds();
    if (b.isValid()) {
      map.fitBounds(b);
    }
    document.getElementById('status').textContent =
      'Loaded ' + (data.features ? data.features.length : 0) + ' neighborhoods.';
  })
  .catch(function (err) {
    document.getElementById('status').textContent =
      'Could not load neighborhoods.geojson: ' + err.message +
      '. Check that you are using http://localhost:8000 and not file://';
  });
