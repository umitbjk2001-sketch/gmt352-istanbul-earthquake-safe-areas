-- ARTIFICIAL (synthetic) data for the course requirement. Reproducible: fixed random seed.
SELECT setseed(0.352);

-- 1) Supply items (8) and organisations (6)
INSERT INTO supply_item (name, unit, need_per_person_day) VALUES
 ('Drinking water', 'litre', 15),
 ('Tent', 'piece', 0.2),
 ('Blanket', 'piece', 1),
 ('Hot meal', 'portion', 3),
 ('First-aid kit', 'piece', 0.01),
 ('Portable toilet', 'piece', 0.05),
 ('Power generator', 'piece', 0.002),
 ('Hygiene kit', 'piece', 0.25);

INSERT INTO organisation (name, type) VALUES
 ('AFAD Istanbul', 'government'),
 ('Bagcilar Municipality', 'municipality'),
 ('Istanbul Metropolitan Municipality', 'municipality'),
 ('Turkish Red Crescent', 'ngo'),
 ('AKUT', 'ngo'),
 ('Neighbourhood Disaster Volunteers', 'volunteer');

-- 2) Access links: each neighbourhood to its 10 nearest safe areas.
--    Distance = straight line (centroid to nearest park edge) x 1.3 detour factor (we have no road network yet).
--    Allocated people = neighbourhood population shared in proportion to capacity (simplification).
INSERT INTO access_link (neighbourhood_id, area_id, network_distance_m, allocated_people)
SELECT neighbourhood_id, area_id, dist, round(population * capacity::numeric / sum(capacity) OVER (PARTITION BY neighbourhood_id))::integer
FROM (
    SELECT n.neighbourhood_id, n.population, a.area_id, a.capacity,
           round((ST_Distance(ST_Centroid(n.geom), a.geom) * 1.3)::numeric, 1) AS dist,
           row_number() OVER (PARTITION BY n.neighbourhood_id ORDER BY ST_Distance(ST_Centroid(n.geom), a.geom)) AS rk
    FROM neighbourhood n CROSS JOIN safe_area a
    WHERE a.suitability <> 'unsuitable'
) t
WHERE rk <= 10;

-- 3) Stock: random 3 items per usable area, random owner organisation, random quantity
INSERT INTO stock (area_id, item_id, org_id, quantity)
SELECT a.area_id, i.item_id, 1 + floor(random() * 6)::int,
       round((a.capacity * i.need_per_person_day * (0.2 + random() * 1.2))::numeric, 2)
FROM safe_area a
CROSS JOIN LATERAL (
    SELECT item_id, need_per_person_day FROM supply_item ORDER BY random() LIMIT 3
) i
WHERE a.suitability <> 'unsuitable';

-- 4) Condition reports: 3 per area on average, random role, date, condition
INSERT INTO condition_report (area_id, reporter_role, reported_at, condition)
SELECT a.area_id,
       (ARRAY['municipality staff','volunteer','AFAD officer','resident'])[1 + floor(random() * 4)::int],
       timestamp '2026-10-01' + random() * interval '80 days',
       (ARRAY['open and accessible','partly blocked','fenced - entrance locked','occupied by parked vehicles','construction in progress','lighting out of order'])[1 + floor(random() * 6)::int]
FROM safe_area a, generate_series(1, 3) g;

-- 5) Check: record counts per table (target: more than 200 artificial records in total)
SELECT 'access_link' AS tbl, count(*) FROM access_link
UNION ALL SELECT 'supply_item', count(*) FROM supply_item
UNION ALL SELECT 'organisation', count(*) FROM organisation
UNION ALL SELECT 'stock', count(*) FROM stock
UNION ALL SELECT 'condition_report', count(*) FROM condition_report;
