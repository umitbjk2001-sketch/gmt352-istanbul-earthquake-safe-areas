-- GMT 352 Final Project: load the IBB earthquake scenario results for Bagcilar
-- Source: IBB Open Data, "Deprem Senaryosu Analiz Sonuclari" (Mw 7.5, night scenario).
-- The source CSV is Windows-1254 encoded; this script is plain UTF-8 and holds only the 22 Bagcilar rows.
-- Run this script once.

-- 1. Staging table with the scenario columns as published
CREATE TABLE ibb_scenario (
    ilce_adi                     text,
    mahalle_adi                  text,
    mahalle_koy_uavt             integer PRIMARY KEY,
    cok_agir_hasarli_bina_sayisi integer,
    agir_hasarli_bina_sayisi     integer,
    orta_hasarli_bina_sayisi     integer,
    hafif_hasarli_bina_sayisi    integer,
    can_kaybi_sayisi             integer,
    agir_yarali_sayisi           integer,
    hastanede_tedavi_sayisi      integer,
    hafif_yarali_sayisi          integer,
    dogalgaz_boru_hasari         integer,
    icme_suyu_boru_hasari        integer,
    atik_su_boru_hasari          integer,
    gecici_barinma               integer
);

INSERT INTO ibb_scenario VALUES
    ('BAĞCILAR', '100. YIL', 40176, 6, 22, 186, 665, 7, 3, 25, 61, 0, 0, 1, 1233),
    ('BAĞCILAR', 'BAĞLAR', 40155, 36, 86, 315, 455, 33, 19, 90, 165, 1, 1, 3, 3267),
    ('BAĞCILAR', 'BARBAROS', 40157, 36, 74, 273, 453, 50, 28, 133, 242, 0, 1, 2, 2646),
    ('BAĞCILAR', 'ÇINAR', 40163, 45, 86, 360, 720, 82, 45, 215, 390, 1, 1, 2, 2548),
    ('BAĞCILAR', 'DEMİRKAPI', 40171, 43, 108, 509, 1013, 71, 39, 192, 368, 1, 1, 3, 3443),
    ('BAĞCILAR', 'EVREN', 40169, 54, 144, 657, 1233, 70, 38, 190, 367, 1, 2, 4, 3236),
    ('BAĞCILAR', 'FATİH', 40172, 25, 62, 334, 808, 40, 21, 107, 208, 1, 1, 2, 2332),
    ('BAĞCILAR', 'FEVZİ ÇAKMAK', 40173, 27, 64, 311, 673, 44, 24, 118, 224, 1, 1, 2, 2593),
    ('BAĞCILAR', 'GÖZTEPE', 40175, 19, 53, 287, 683, 25, 15, 71, 144, 1, 1, 2, 1930),
    ('BAĞCILAR', 'GÜNEŞLİ', 40168, 47, 114, 507, 961, 71, 39, 190, 358, 1, 1, 3, 4189),
    ('BAĞCILAR', 'HÜRRİYET', 40156, 49, 99, 367, 570, 65, 35, 171, 307, 1, 1, 2, 2802),
    ('BAĞCILAR', 'İNÖNÜ', 40159, 46, 90, 326, 525, 64, 38, 169, 304, 0, 1, 2, 2718),
    ('BAĞCILAR', 'KAZIM KARABEKİR', 40158, 46, 94, 360, 607, 66, 38, 174, 316, 1, 1, 2, 3061),
    ('BAĞCILAR', 'KEMALPAŞA', 40174, 20, 50, 284, 682, 30, 16, 81, 160, 0, 0, 1, 2045),
    ('BAĞCILAR', 'KİRAZLI', 40166, 51, 119, 501, 902, 76, 42, 203, 380, 1, 1, 3, 4099),
    ('BAĞCILAR', 'MAHMUTBEY', 40170, 47, 144, 694, 1236, 39, 23, 110, 209, 1, 2, 5, 1740),
    ('BAĞCILAR', 'MERKEZ', 40162, 26, 52, 221, 434, 52, 28, 137, 251, 1, 0, 2, 2323),
    ('BAĞCILAR', 'SANCAKTEPE', 40164, 23, 49, 215, 419, 35, 19, 92, 171, 0, 1, 2, 1620),
    ('BAĞCILAR', 'YAVUZ SELİM', 40165, 30, 69, 298, 568, 47, 26, 125, 234, 1, 1, 2, 2432),
    ('BAĞCILAR', 'YENİGÜN', 40161, 24, 43, 186, 373, 54, 29, 138, 250, 0, 0, 2, 2068),
    ('BAĞCILAR', 'YENİMAHALLE', 40167, 29, 73, 332, 634, 48, 26, 128, 242, 1, 1, 2, 2821),
    ('BAĞCILAR', 'YILDIZTEPE', 40160, 67, 130, 478, 783, 110, 61, 289, 518, 1, 1, 3, 4367);

-- 2. Helper that makes Turkish names comparable (no dependence on the database locale)
CREATE FUNCTION tr_norm(t text) RETURNS text
LANGUAGE sql IMMUTABLE AS $$
    SELECT regexp_replace(
             regexp_replace(
               translate(t,
                 'ABCDEFGHIJKLMNOPQRSTUVWXYZıİğĞüÜşŞöÖçÇâÂîÎûÛ',
                 'abcdefghijklmnopqrstuvwxyziigguussooccaaiiuu'),
               '\s*mahallesi\s*$', ''),
             '[^a-z0-9]', '', 'g')
$$;

-- 3. One extra column for the shelter demand estimate
ALTER TABLE neighbourhood ADD COLUMN temp_shelter_need integer;

-- 4. Copy the scenario values into the neighbourhood table.
--    damaged_buildings = very heavily + heavily damaged buildings.
--    The OSM polygon "15 Temmuz" is called EVREN in the IBB scenario data (same neighbourhood).
UPDATE neighbourhood n
SET uavt_code         = s.mahalle_koy_uavt,
    damaged_buildings = s.cok_agir_hasarli_bina_sayisi + s.agir_hasarli_bina_sayisi,
    temp_shelter_need = s.gecici_barinma
FROM ibb_scenario s
WHERE tr_norm(n.name) = tr_norm(s.mahalle_adi)
   OR (tr_norm(n.name) = '15temmuz' AND tr_norm(s.mahalle_adi) = 'evren');

-- 5. Check: every neighbourhood should now have a UAVT code (expect 22 of 22)
SELECT count(*) AS total, count(uavt_code) AS matched FROM neighbourhood;
SELECT neighbourhood_id, name, uavt_code, damaged_buildings, temp_shelter_need
FROM neighbourhood
ORDER BY name;
