-- Candidate safe areas = OSM parks (leisure=park) larger than 500 m2 in Bagcilar.
-- Capacity = area / 1.5 m2 per person (planning assumption, see README).
-- Suitability rule (our own assumption): >= 5000 m2 suitable, 1000-5000 conditional, 500-1000 unsuitable.
INSERT INTO safe_area (neighbourhood_id, name, area_m2, capacity, suitability, geom)
SELECT n.neighbourhood_id,
       coalesce(to_jsonb(p)->>'name', 'Unnamed park ' || p.id),
       round(ST_Area(g.geom)::numeric, 2),
       floor(ST_Area(g.geom) / 1.5)::integer,
       CASE WHEN ST_Area(g.geom) >= 5000 THEN 'suitable'
            WHEN ST_Area(g.geom) >= 1000 THEN 'conditional'
            ELSE 'unsuitable' END,
       g.geom
FROM osm_park p
CROSS JOIN LATERAL (
    SELECT ST_Multi(ST_CollectionExtract(ST_MakeValid(ST_Transform(p.geom, 32635)), 3)) AS geom
) g
JOIN neighbourhood n ON ST_Intersects(n.geom, ST_PointOnSurface(g.geom))
WHERE ST_Area(g.geom) >= 500;

SELECT suitability, count(*) AS parks, sum(area_m2) AS total_m2, sum(capacity) AS total_capacity
FROM safe_area GROUP BY suitability ORDER BY suitability;

SELECT count(*) AS osm_parks_total FROM osm_park;
