# Project Overview 

The project is built on the OurAirports dataset using Databricks and dbt (Medallion Architecture), with an incremental-ready pipeline design. 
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

---
## Data Vault Modeling

### Data Modeling Checklist

#### 1. Define Grains (What each row represnts?)
`runways`: Each row represents a runway for an airport, one airport might have many runways  
`airport_comments`: Each row represents a comment for an airport, one airport might have many comments  
`countries`: Each row represents a country, many airports can be located in the same country  
`regions`: Each row represents a region inside a country, many airports can be located in the same region and many regions can be in one country  
`airports`: Each row represents an airport  
`airport_frequencies`: Each row represents an airport frequency, one airport can have many frequencies  

#### 2. Define Unique Keys for each table
**`runways`**: id,  
**`airport_comments`**: id  
**`countries`**: id, code  
**`regions`**: id, code  
**`airports`**: id, ident  
**`airport_frequencies`**: id  

#### 3. Check Functional Dependencies
**`runways`, `airport_frequencies`, `airport_comments`**: 1:1 mapping between `airport_ref` and `airport_ident` in both directions  
**`airports`**: N:1 mapping from `iso_region` to `iso_country` in a one direction  

#### 4. Check Partial Dependencies (2NF)
No partial dependencies apply to the current raw tables because every table uses a single column primary key

#### 5. Check Transitive Dependencies (3NF)
**`raw_airports`**: `id` -> `iso_region` -> `iso_country`  
**`raw_runways`, `raw_airport_frequencies`, `raw_airport_comments`**: `id` -> `airport_ref` -> `airport_ident`  

#### 6. Choose the Appropriate Design
The goal of this project is analytical reporting (Data Warehouse). Therefore, the project uses a two-layer architecture:  
-  **Integration Layer (Data Vault)**: Separates business keys (Hubs), relationships (Links), and descriptive attributes (Satellites)  
-  **Reporting Layer (Star Schema)**: Models the data into Fact and Dimension tables optimized for BI dashboards and analytical queries.  
