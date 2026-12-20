# Project Overview 

The project is built on the **OurAirports** dataset using **Databricks** and **dbt** (Medallion Architecture), with an **incremental-ready** pipeline design. 
The goal of this project is to transform rawd ata into clean, tested, and analytics-ready dimensional models suitable for BI reporting, while keeping updates efficient and idempotent as new data arrives.

---

## Entity-Relationship Diagram 

![Raw ERD](docs/raw_erd.png)


---
## Data Profiling & Quality Findings

### Orphan `iso_region` (`CF-VR`)
  2 airports in Central African Republic (`CF`) reference `iso_region = 'CF-VR'`, which does not exist in `raw_regions`:
  * `id: 31687` | `ident: FEFI` | Birao Airport
  * `id: 32084` | `ident: FEGO` | Ouanda Djallé Airport

### Malformed Column Names in `raw_airport_comments`
Raw CSV ingestion preserved leading spaces and literal double quotes in headers (`` ` "airportRef"` ``, `` ` "threadRef"` ``)

### `threadRef` Is Not a Self-Referencing Foreign Key
9,135 rows have non-null `threadRef` values that do not match any `id` in `raw_airport_comments`. It as a thread grouping identifier rather than a parent comment FK

### Denormalized & Redundant Columns
`airport_ident` / `airportIdent` in `runways`, `airport_frequencies`, and `airport_comments` are denormalized copies of `airports.ident`
`continent` is stored as a repeated string across `countries`, `regions` and `airports` (no separate `continents` table)

### Continent Discrepancies
 `airports.continent` differs from `countries.continent` for valid transcontinental countries and overseas territories

### Frequency Range Note
 `airport_frequencies.frequency_mhz` ranges from `0` to `1795.5`
