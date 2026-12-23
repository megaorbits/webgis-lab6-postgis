SELECT json_build_object(
  'type', 'FeatureCollection',
  'features', json_agg(
    json_build_object(
      'type', 'Feature',
      'geometry', ST_AsGeoJSON(
        ST_Transform(
          ST_SimplifyPreserveTopology(geom, 20),
          4326
        )
      )::json,
      'properties', json_build_object(
        'name', name,
        'boroname', boroname,
        'popn', popn,
        'popn_per_km2', round(popn_per_km2::numeric, 2)
      )
    )
  )
)
FROM nbhd_density;
