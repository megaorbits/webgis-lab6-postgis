# Web GIS Lab 6: Spatial SQL with PostGIS (NYC)

**Student Name:** Muhammad Ahmad  
**Roll No:** 538160  
**Course:** Web GIS — MS Remote Sensing and GIS (IGIS, SCEE, NUST)  
**Environment:** PostgreSQL 18.6 / PostGIS 3.6.2 (Database: `nyc`, SRID: `EPSG:26918`)

---

## Overview

End-to-end spatial SQL workflow using the PostGIS NYC workshop dataset: restoring spatial tables and loading shapefiles with `shp2pgsql`, running attribute, geometry, projection, spatial relationship, and spatial join queries, benchmarking GiST spatial indexes, exporting a simplified WGS84 (`EPSG:4326`) GeoJSON layer, and serving an interactive Leaflet choropleth map of NYC neighborhood population density.

![NYC Neighborhood Population Density Leaflet Map](screenshots/08_checkpoint4_leaflet_map.png)

---

## Deliverables & Repository Structure

| Path | Description |
| --- | --- |
| `answersheet.pdf` | Completed lab answer sheet (Tables A1–A6) |
| `answers.sql` | All SQL queries for Tasks 1–12 |
| `export_geojson.sql` | Task 12 query exporting `nbhd_density` as WGS84 GeoJSON |
| `538160_Lab_PostGIS.zip` | Submission archive containing `answersheet.pdf`, `answers.sql`, `export_geojson.sql`, `app/`, and `screenshots/` |
| `app/index.html` | Leaflet map container and status bar |
| `app/app.js` | Choropleth styling (`0–40,000+` persons/km²), popups, and GeoJSON loader |
| `app/neighborhoods.geojson` | Exported 129 NYC neighborhood features (`EPSG:4326`, 20 m topology-preserving simplification) |
| `screenshots/` | Verification screenshots for Checkpoints 1–4 and key tasks |
| `data/` | PostGIS workshop dataset and documentation |

---

## Checkpoints Verified

- **Checkpoint 1 — PostGIS Extension:** Verified `POSTGIS="3.6.2 3.6.2"` on PostgreSQL `18.6` (`screenshots/01_checkpoint1_postgis_version.png`).
- **Checkpoint 2 — Data Load & SRID:** Verified all 4 restored tables (`nyc_census_blocks`: 38,794; `nyc_neighborhoods`: 129; `nyc_streets`: 19,091; `nyc_subway_stations`: 491) in `EPSG:26918`, plus `nyc_census_blocks_2000` (36,592 rows) loaded via `shp2pgsql -D -I -s 26918` (`screenshots/02_checkpoint2_load_verification.png`, `screenshots/03_task4_shp2pgsql.png`).
- **Checkpoint 3 — Spatial Relationships & Joins:** Verified Atlantic Commons queries, Little Italy station (`Spring St`, route `6`), 6-train neighborhoods (`15`), Battery Park evacuation (`17,153`), highest-density neighborhoods (`North Sutton Area`: 68,435.13/km², `East Village`: 50,404.48/km²), and A-train vs. citywide demographics (`screenshots/06_checkpoint3_spatial_joins.png`).
- **Task 10 — Spatial Index Benchmark:** GiST index reduced query execution time from `83.600 ms` (`Parallel Seq Scan`) to `1.923 ms` (`Index Scan`) — a **43.47× speedup** (`screenshots/07_task10_index_benchmark.png`).
- **Checkpoint 4 — Leaflet Choropleth Map:** Served `app/` over HTTP and verified `Loaded 129 neighborhoods.` with working choropleth styling and popups (`screenshots/08_checkpoint4_leaflet_map.png`).

---

## Running the Leaflet Map Locally

Serve the `app/` directory over HTTP (do not open `index.html` via `file://` due to browser `fetch()` restrictions):

```powershell
cd app
python -m http.server 8000
```

Then open `http://localhost:8000` in your browser.
