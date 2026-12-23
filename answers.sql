-- ============================================================================
-- Web GIS Lab 6: Spatial SQL with PostGIS (NYC)
-- Student: Muhammad Ahmad
-- Roll No: 538160
-- Course:  Web GIS, MS Remote Sensing and GIS (IGIS, SCEE, NUST)
-- File:    answers.sql
-- ============================================================================

-- Task 1: Create a spatial database and verify PostGIS
-- (Executed against postgres maintenance DB before connecting to nyc:)
-- DROP DATABASE IF EXISTS nyc;
-- CREATE DATABASE nyc OWNER postgres;
CREATE EXTENSION IF NOT EXISTS postgis;
SELECT postgis_full_version();

-- Task 2: Restore the workshop data
-- Executed via CLI:
-- pg_restore --no-owner -U postgres -d nyc nyc_data.backup

-- Task 3: Confirm what arrived (row counts and geometry_columns)
SELECT 'nyc_census_blocks' AS table_name, count(*) AS rows FROM nyc_census_blocks
UNION ALL SELECT 'nyc_neighborhoods', count(*) FROM nyc_neighborhoods
UNION ALL SELECT 'nyc_streets', count(*) FROM nyc_streets
UNION ALL SELECT 'nyc_subway_stations', count(*) FROM nyc_subway_stations;

SELECT f_table_name, f_geometry_column, srid, type
FROM geometry_columns
WHERE f_table_schema = 'public'
ORDER BY f_table_name;

-- Task 4: Load a shapefile yourself (nyc_census_blocks_2000)
-- Executed via CLI from the 2000 directory:
-- shp2pgsql -D -I -s 26918 nyc_census_blocks_2000.shp public.nyc_census_blocks_2000 | psql -U postgres -d nyc
SELECT count(*) AS rows_2000 FROM nyc_census_blocks_2000;
SELECT ST_SRID(geom) AS srid FROM nyc_census_blocks_2000 LIMIT 1;

-- Task 5: Part B - Simple SQL (Question 1: Total records in nyc_streets)
SELECT count(*) AS total_streets
FROM nyc_streets;

-- Task 5: Part B - Simple SQL (Question 2: Streets with name starting with B)
SELECT count(*) AS streets_starting_with_b
FROM nyc_streets
WHERE name LIKE 'B%';

-- Task 5: Part B - Simple SQL (Question 3: Total population of New York City)
SELECT Sum(popn_total) AS total_population
FROM nyc_census_blocks;

-- Task 5: Part B - Simple SQL (Question 4: Population of The Bronx)
SELECT Sum(popn_total) AS bronx_population
FROM nyc_census_blocks
WHERE boroname = 'The Bronx';

-- Task 5: Part B - Simple SQL (Question 5: Neighborhoods per borough)
SELECT boroname, count(*) AS num_neighborhoods
FROM nyc_neighborhoods
GROUP BY boroname
ORDER BY boroname;

-- Task 5: Part B - Simple SQL (Question 6: White population percentage per borough)
SELECT boroname,
       100.0 * Sum(popn_white) / Sum(popn_total) AS white_pct
FROM nyc_census_blocks
GROUP BY boroname
ORDER BY boroname;

-- Task 6: Part C - What is in the geometry column (West Village & top 5 longest streets)
SELECT ST_GeometryType(geom) AS geom_type,
       ST_SRID(geom) AS srid,
       ST_NPoints(geom) AS n_points
FROM nyc_neighborhoods
WHERE name = 'West Village';

SELECT name, ST_Length(geom) AS length_m
FROM nyc_streets
ORDER BY length_m DESC
LIMIT 5;

-- Task 7: Part C - What a projection costs you (area inflation & Broad St coordinates)
SELECT name, ST_Area(geom) / 1000000.0 AS area_km2_utm
FROM nyc_neighborhoods
WHERE name = 'West Village';

SELECT name, ST_Area(ST_Transform(geom, 3857)) / 1000000.0 AS area_km2_mercator
FROM nyc_neighborhoods
WHERE name = 'West Village';

SELECT name, ST_Area(ST_Transform(geom, 3857)) / ST_Area(geom) AS inflation
FROM nyc_neighborhoods
WHERE name = 'West Village';

SELECT name,
       ST_X(ST_Transform(geom, 4326)) AS lon,
       ST_Y(ST_Transform(geom, 4326)) AS lat
FROM nyc_subway_stations
WHERE name = 'Broad St';

-- Task 8: Part D - Spatial relationships (Question 1: Geometry value of Atlantic Commons)
SELECT name, ST_AsText(geom) AS geom_wkt
FROM nyc_streets
WHERE name = 'Atlantic Commons';

-- Task 8: Part D - Spatial relationships (Question 2: Neighborhood and borough of Atlantic Commons)
SELECT n.name AS neighborhood, n.boroname
FROM nyc_neighborhoods AS n
JOIN nyc_streets AS s
  ON ST_Intersects(n.geom, s.geom)
WHERE s.name = 'Atlantic Commons';

-- Task 8: Part D - Spatial relationships (Question 3: Streets joining Atlantic Commons)
SELECT DISTINCT s.name
FROM nyc_streets AS s
JOIN nyc_streets AS ac
  ON ST_DWithin(s.geom, ac.geom, 0.1)
WHERE ac.name = 'Atlantic Commons'
  AND s.gid <> ac.gid
ORDER BY s.name;

-- Task 8: Part D - Spatial relationships (Question 4: People living within 50 m of Atlantic Commons)
SELECT Sum(c.popn_total) AS popn_within_50m
FROM nyc_census_blocks AS c
JOIN nyc_streets AS s
  ON ST_DWithin(c.geom, s.geom, 50)
WHERE s.name = 'Atlantic Commons';

-- Task 9: Part E - Spatial joins (Question 1: Subway station in Little Italy and its route)
SELECT s.name, s.routes
FROM nyc_subway_stations AS s
JOIN nyc_neighborhoods AS n
  ON ST_Contains(n.geom, s.geom)
WHERE n.name = 'Little Italy';

-- Task 9: Part E - Spatial joins (Question 2: Distinct neighborhoods served by the 6 train)
SELECT count(DISTINCT n.name) AS distinct_neighborhoods
FROM nyc_neighborhoods AS n
JOIN nyc_subway_stations AS s
  ON ST_Contains(n.geom, s.geom)
WHERE strpos(s.routes, '6') > 0;

-- Task 9: Part E - Spatial joins (Question 3: People evacuated from Battery Park)
SELECT Sum(c.popn_total) AS battery_park_popn
FROM nyc_census_blocks AS c
JOIN nyc_neighborhoods AS n
  ON ST_Intersects(n.geom, c.geom)
WHERE n.name = 'Battery Park';

-- Task 9: Part E - Spatial joins (Question 4: Highest and second-highest population density neighborhoods)
SELECT n.name,
       n.boroname,
       Sum(c.popn_total) / (ST_Area(n.geom) / 1000000.0) AS popn_per_km2
FROM nyc_neighborhoods AS n
JOIN nyc_census_blocks AS c
  ON ST_Intersects(n.geom, c.geom)
GROUP BY n.name, n.boroname, n.geom
ORDER BY popn_per_km2 DESC
LIMIT 2;

-- Task 9: Part E - Spatial joins (Question 5: Demographics within 200 m of an A train station)
SELECT 100.0 * Sum(c.popn_white) / Sum(c.popn_total) AS white_pct,
       100.0 * Sum(c.popn_black) / Sum(c.popn_total) AS black_pct,
       Sum(c.popn_total) AS total_popn
FROM nyc_census_blocks AS c
JOIN nyc_subway_stations AS s
  ON ST_DWithin(c.geom, s.geom, 200)
WHERE strpos(s.routes, 'A') > 0;

-- Task 9: Part E - Spatial joins (Question 6: Demographics for the whole city)
SELECT 100.0 * Sum(popn_white) / Sum(popn_total) AS white_pct,
       100.0 * Sum(popn_black) / Sum(popn_total) AS black_pct,
       Sum(popn_total) AS total_popn
FROM nyc_census_blocks;

-- Task 10: Part F - Spatial indexing (drop index, benchmark, recreate index, VACUUM ANALYZE, benchmark)
DROP INDEX IF EXISTS nyc_census_blocks_geom_idx;

EXPLAIN ANALYZE
SELECT count(blocks.blkid)
FROM nyc_census_blocks blocks
JOIN nyc_subway_stations subways
  ON ST_Contains(blocks.geom, subways.geom)
WHERE subways.name LIKE 'B%';

CREATE INDEX nyc_census_blocks_geom_idx
ON nyc_census_blocks
USING GIST (geom);

VACUUM ANALYZE nyc_census_blocks;

EXPLAIN ANALYZE
SELECT count(blocks.blkid)
FROM nyc_census_blocks blocks
JOIN nyc_subway_stations subways
  ON ST_Contains(blocks.geom, subways.geom)
WHERE subways.name LIKE 'B%';

-- Task 11: Part G - Build the table the map draws (nbhd_density)
DROP TABLE IF EXISTS nbhd_density;
CREATE TABLE nbhd_density AS
SELECT n.name,
       n.boroname,
       Sum(c.popn_total) AS popn,
       ST_Area(n.geom) / 1000000.0 AS area_km2,
       Sum(c.popn_total) / (ST_Area(n.geom) / 1000000.0) AS popn_per_km2,
       n.geom AS geom
FROM nyc_neighborhoods AS n
JOIN nyc_census_blocks AS c
  ON ST_Intersects(n.geom, c.geom)
GROUP BY n.name, n.boroname, n.geom;

SELECT count(*) AS density_rows FROM nbhd_density;

-- Task 12: Part G - Export nbhd_density as GeoJSON FeatureCollection (also saved in export_geojson.sql)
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
