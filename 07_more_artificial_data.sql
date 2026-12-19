-- ARTIFICIAL (synthetic) data. The course rubric asks for at least 200 rows per table.
-- supply_item: the 8 base items offered by 24 artificial suppliers (A-X) = 192 more rows -> 200 rows.
INSERT INTO supply_item (name, unit, need_per_person_day)
SELECT b.name || ' - supplier ' || chr(64 + s.n), b.unit, b.need_per_person_day
FROM supply_item b
CROSS JOIN generate_series(1, 24) AS s(n)
WHERE b.item_id <= 8;

-- organisation: 194 artificial neighbourhood-level groups -> 200 rows.
SELECT setseed(0.353);
INSERT INTO organisation (name, type)
SELECT 'Neighbourhood support group ' || lpad(g::text, 3, '0'),
       (ARRAY['volunteer','ngo','municipality','government','company'])[1 + floor(random() * 5)::int]
FROM generate_series(1, 194) AS g;

-- Check: row counts of all tables (real tables: neighbourhood, safe_area)
SELECT 'neighbourhood' AS tbl, count(*) FROM neighbourhood
UNION ALL SELECT 'safe_area', count(*) FROM safe_area
UNION ALL SELECT 'access_link', count(*) FROM access_link
UNION ALL SELECT 'supply_item', count(*) FROM supply_item
UNION ALL SELECT 'organisation', count(*) FROM organisation
UNION ALL SELECT 'stock', count(*) FROM stock
UNION ALL SELECT 'condition_report', count(*) FROM condition_report;
