-- ============ SAMPLE QUERIES (GMT 352) ============
-- Run ONE query at a time: select its text with the mouse, then press the play button.

-- Q1. Capacity versus population per neighbourhood (are there enough safe areas?)
SELECT n.name, n.population,
       count(a.area_id)                              AS parks,
       coalesce(sum(a.capacity), 0)                  AS capacity,
       round(coalesce(sum(a.capacity), 0)::numeric / n.population * 100, 1) AS capacity_pct_of_population
FROM neighbourhood n
LEFT JOIN safe_area a ON a.neighbourhood_id = n.neighbourhood_id AND a.suitability <> 'unsuitable'
GROUP BY n.neighbourhood_id, n.name, n.population
ORDER BY capacity_pct_of_population;

-- Q2. Capacity of usable parks within 500 m walking distance, per resident (priority ranking)
SELECT n.name, n.population,
       coalesce(sum(a.capacity) FILTER (WHERE l.network_distance_m <= 500), 0) AS capacity_within_500m,
       round(coalesce(sum(a.capacity) FILTER (WHERE l.network_distance_m <= 500), 0)::numeric / n.population, 2) AS capacity_per_person
FROM neighbourhood n
LEFT JOIN access_link l ON l.neighbourhood_id = n.neighbourhood_id
LEFT JOIN safe_area a   ON a.area_id = l.area_id
GROUP BY n.neighbourhood_id, n.name, n.population
ORDER BY capacity_per_person;

-- Q3. Spatial query: usable safe areas within 500 m of the centre of Yildiztepe, nearest first
SELECT a.area_id, a.name, a.suitability, a.capacity,
       round(ST_Distance(a.geom, c.pt)::numeric) AS distance_m
FROM safe_area a,
     (SELECT ST_Centroid(geom) AS pt FROM neighbourhood WHERE uavt_code = 40160) c
WHERE ST_DWithin(a.geom, c.pt, 500) AND a.suitability <> 'unsuitable'
ORDER BY distance_m;

-- Q4. Drinking-water gap: parks whose water stock is below the need (15 L per person per day)
SELECT a.area_id, a.name, a.capacity,
       a.capacity * i.need_per_person_day               AS water_need_litres,
       coalesce(sum(s.quantity), 0)                      AS water_stock_litres,
       a.capacity * i.need_per_person_day - coalesce(sum(s.quantity), 0) AS shortage_litres
FROM safe_area a
CROSS JOIN supply_item i
LEFT JOIN stock s ON s.area_id = a.area_id AND s.item_id = i.item_id
WHERE i.name = 'Drinking water' AND a.suitability <> 'unsuitable'
GROUP BY a.area_id, a.name, a.capacity, i.need_per_person_day
HAVING coalesce(sum(s.quantity), 0) < a.capacity * i.need_per_person_day
ORDER BY shortage_litres DESC
LIMIT 10;

-- Q5. Latest condition report per park, then count how many parks are in each condition
SELECT condition, count(*) AS parks
FROM (
    SELECT DISTINCT ON (area_id) area_id, condition
    FROM condition_report
    ORDER BY area_id, reported_at DESC
) latest
GROUP BY condition
ORDER BY parks DESC;

-- Q6. Temporary shelter need (IBB scenario) versus usable capacity inside each neighbourhood
SELECT n.name, n.temp_shelter_need, n.damaged_buildings,
       coalesce(sum(a.capacity) FILTER (WHERE a.suitability = 'suitable'), 0) AS capacity_suitable_parks
FROM neighbourhood n
LEFT JOIN safe_area a ON a.neighbourhood_id = n.neighbourhood_id
GROUP BY n.neighbourhood_id, n.name, n.temp_shelter_need, n.damaged_buildings
ORDER BY n.temp_shelter_need DESC;

-- Q7. EXPLAIN ANALYZE of the spatial search in Q3 (with the GiST index, and with the index forced off)
EXPLAIN ANALYZE
SELECT a.area_id FROM safe_area a
WHERE ST_DWithin(a.geom, (SELECT ST_Centroid(geom) FROM neighbourhood WHERE uavt_code = 40160), 500);
