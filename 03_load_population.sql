-- Neighbourhood population, Bagcilar, end of 2025 (TUIK address-based population registration, via i24haber.com / atlasbig.com.tr; sum = 707,635)
UPDATE neighbourhood n
SET population = v.pop
FROM (VALUES
 ('demirkapi',54601),('15temmuz',49634),('100yil',44925),('gunesli',44175),
 ('goztepe',40178),('fatih',39414),('kirazli',39023),('yildiztepe',35528),
 ('yenimahalle',34524),('fevzicakmak',32776),('cinar',32526),('kemalpasa',31131),
 ('yavuzselim',26892),('merkez',26590),('kazimkarabekir',26441),('mahmutbey',25535),
 ('hurriyet',24973),('inonu',22370),('yenigun',20552),('barbaros',19786),
 ('sancaktepe',18984),('baglar',17077)
) AS v(key, pop)
WHERE tr_norm(n.name) = v.key;

SELECT count(*) AS total, count(population) AS with_pop, sum(population) AS sum_pop FROM neighbourhood;
