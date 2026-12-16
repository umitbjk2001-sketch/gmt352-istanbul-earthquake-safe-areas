# Earthquake Safe Areas in Istanbul: Capacity, Access and Needs

GMT 352 Geographical Information Systems, Final Project
Hacettepe University, Department of Geomatics Engineering
Instructor: Dr. Berk Anbaroğlu

## 1. UN Sustainable Development Goal

- **Goal 11:** Sustainable cities and communities
- **Target 11.5:** Reduce the number of people killed and affected by disasters
- **Indicator 11.5.1:** Number of deaths, missing persons and directly affected persons attributed to disasters per 100,000 population
- **Supporting:** 11.7.1 (open space for public use) and 11.b.2 (local disaster risk reduction strategies)

**Contribution:** the system does not measure 11.5.1 itself, which is recorded after disasters. It uses scenario estimates to show, per 100,000 residents, how many people may be affected and how many lack a reachable safe area with enough space.

## 2. Problem definition

After a major earthquake, people need an open area that is safe, reachable on foot, large enough and supplied with basic needs. This project asks, for the pilot district of **Bağcılar**:

1. Which neighbourhoods can reach a candidate safe area within 500 m along the street network?
2. Is there enough space per person?
3. What supplies and services are needed at each area, and where are the gaps?

**Why it is a complex geospatial process:** it combines scenario damage estimates, population, open space geometry, network analysis, capacity allocation and needs estimation.

## 3. Related work

Aman, D. D., & Aytac, G. (2022). Multi-criteria decision making for city-scale infrastructure of post-earthquake assembly areas: Case study of Istanbul. *International Journal of Disaster Risk Reduction, 67*, 102668. https://doi.org/10.1016/j.ijdrr.2021.102668

The study combines GIS with the analytic hierarchy process to evaluate potential assembly areas in neighbourhoods of Bağcılar. It designates 107 areas in seven neighbourhoods and shows that not every open area is safe.

**Use in our design:** open spaces are treated as candidates and screened against suitability criteria before capacity is calculated.

## 4. Planning assumptions (adjustable)

| Parameter | Initial value | Basis |
|---|---|---|
| Space per person | 1.5 m² | Savaş & Çağdaş, [Istanbul assembly point study](https://doi.org/10.1007/978-3-030-52406-7_2) |
| Maximum walking distance | 500 m | Same study |
| Water per person per day | 15 L | Sphere Handbook (2018) |
| People per toilet | 20 | Sphere Handbook (2018) |

## 5. Datasets (real life)

| Dataset | Source | Use |
|---|---|---|
| [Earthquake scenario results](https://data.ibb.gov.tr/dataset/deprem-senaryosu-analiz-sonuclari) (Mw 7.5, night) | İBB Open Data | Damage, infrastructure damage, temporary shelter demand per neighbourhood |
| Building counts per neighbourhood | İBB Open Data | Building stock |
| Urban open and green area coordinates | İBB Open Data | Candidate safe areas |
| Roads, area polygons, neighbourhood boundaries | OpenStreetMap | Network analysis, area in m² |
| Neighbourhood population | TÜİK | Demand |

Candidate areas are **not** the official AFAD assembly areas.

## 6. Legal aspects

- Disaster management in Türkiye falls under Law No. 7269 and Law No. 5902.
- Law No. 6698 (KVKK) applies to personal data. No real personal data is collected.
- İBB data is used under the İBB Open Data Licence with attribution; OpenStreetMap under the ODbL.

## 7. Ethical aspects

- Results must not be presented as official guidance on where to go in an earthquake.
- Scenario values are estimates, not predictions, and their uncertainty is stated.
- Vulnerable groups (older people, children, persons with disabilities) are considered.
- Neighbourhoods are not labelled in ways that could cause panic or stigma.

## 8. Mini-world

A district has neighbourhoods with a population and scenario damage estimates. It has candidate safe areas with location, size and facilities. Neighbourhood residents are allocated to areas reachable along the street network. Each area has needs (water, toilets, tents, medical support) and a stock of supplies held by responsible organisations. Field users report the condition of areas.

## 9. Stakeholders and actors

| Actor | How the system serves them |
|---|---|
| Residents | Find nearby candidate areas; report problems |
| District municipality | Identify capacity gaps; plan new open space |
| AFAD / İBB disaster units | Prioritise neighbourhoods and supplies |
| Aid organisations and volunteers | See needs and stock per area |
| Neighbourhood heads (muhtar) | Update local information |
| GIS analyst | Maintain data and run analyses |

## 10. Requirements I

**Functional**

- FR1: Store neighbourhoods, candidate areas, roads, facilities, supplies and reports.
- FR2: Screen candidate areas against suitability criteria.
- FR3: Compute network distance from neighbourhoods to areas.
- FR4: Allocate population to areas without exceeding capacity.
- FR5: List neighbourhoods with unserved population.
- FR6: Estimate water and toilet needs per area and compare with stock.
- FR7: Let users report the condition of an area.

**Non-functional**

- NFR1: Use PostgreSQL with PostGIS.
- NFR2: Use one projected, metre-based coordinate reference system.
- NFR3: Record source and date of every dataset.
- NFR4: Keep scripts and queries version-controlled.

**Data requirements:** at least 200 rows per table; artificial records are clearly labelled.

## 11. Schedule

| Date (2026) | Milestone |
|---|---|
| 8 December | Repository, SDG review, problem definition, legal and ethical aspects, requirements I |
| 15 December | Requirements II, diagrams |
| 22 December | Database and queries |
| 27 December, 23:59 | Final report (max 10 pages) uploaded to HADI |
