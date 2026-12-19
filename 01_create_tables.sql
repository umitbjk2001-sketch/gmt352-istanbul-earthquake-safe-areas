-- GMT 352 Final Project: Earthquake Safe Areas in Istanbul (pilot district: Bagcilar)
-- Step 1: create the seven tables of the ER diagram.
-- All geometries use EPSG:32635 (WGS 84 / UTM zone 35N), a metre-based CRS.

CREATE TABLE neighbourhood (
    neighbourhood_id   serial PRIMARY KEY,
    uavt_code          bigint UNIQUE,
    name               text NOT NULL,
    population         integer CHECK (population >= 0),
    damaged_buildings  integer CHECK (damaged_buildings >= 0),
    geom               geometry(MultiPolygon, 32635)
);

CREATE TABLE safe_area (
    area_id            serial PRIMARY KEY,
    neighbourhood_id   integer NOT NULL REFERENCES neighbourhood (neighbourhood_id),
    name               text NOT NULL,
    area_m2            numeric(12, 2) CHECK (area_m2 > 0),
    capacity           integer CHECK (capacity >= 0),
    suitability        text CHECK (suitability IN ('suitable', 'conditional', 'unsuitable')),
    geom               geometry(MultiPolygon, 32635)
);

CREATE TABLE access_link (
    neighbourhood_id   integer NOT NULL REFERENCES neighbourhood (neighbourhood_id),
    area_id            integer NOT NULL REFERENCES safe_area (area_id),
    network_distance_m numeric(10, 1) CHECK (network_distance_m >= 0),
    allocated_people   integer CHECK (allocated_people >= 0),
    PRIMARY KEY (neighbourhood_id, area_id)
);

CREATE TABLE supply_item (
    item_id               serial PRIMARY KEY,
    name                  text NOT NULL,
    unit                  text NOT NULL,
    need_per_person_day   numeric(8, 3) CHECK (need_per_person_day >= 0)
);

CREATE TABLE organisation (
    org_id   serial PRIMARY KEY,
    name     text NOT NULL,
    type     text
);

CREATE TABLE stock (
    stock_id   serial PRIMARY KEY,
    area_id    integer NOT NULL REFERENCES safe_area (area_id),
    item_id    integer NOT NULL REFERENCES supply_item (item_id),
    org_id     integer NOT NULL REFERENCES organisation (org_id),
    quantity   numeric(12, 2) CHECK (quantity >= 0)
);

CREATE TABLE condition_report (
    report_id      serial PRIMARY KEY,
    area_id        integer NOT NULL REFERENCES safe_area (area_id),
    reporter_role  text,
    reported_at    timestamp NOT NULL DEFAULT now(),
    condition      text
);

-- Spatial indexes (GiST) for the two geometry columns
CREATE INDEX neighbourhood_geom_idx ON neighbourhood USING gist (geom);
CREATE INDEX safe_area_geom_idx     ON safe_area     USING gist (geom);
