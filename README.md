# Project Overview 

The project is built on the OurAirports dataset using Databricks and dbt (Medallion Architecture), with an incremental-ready pipeline design. 
The goal of this project is to transform rawd ata into clean, tested, and analytics-ready dimensional models suitable for BI reporting, while keeping updates efficient and idempotent as new data arrives. 
According to OurAirports, the data is updated daily (nightly updates), but it is not clear which time zone this refers to.
Updating the data daily does not mean that all data information is verified on a daily basis. The data relies on contributions from the community, and OurAirports states that it does not guarantee its accuracy.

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

----
### Data Vault Design


![Raw ERD](docs/Data_Valut_Design.png)


**NOTE**  

- SAT_airport_comment_details: There will be 1 SAT, I could make 2 SATs, one for all features and the other one just for the comments body. Still, the table has 16466 rows, and the comments has MIN chars length 1 and MAX char lengths 14810. This is small, and there is no need to create another SAT for the comments body. In the future, if this table becomes larger then we can make another SAT for comments body to reduce redundancy and the load on the pipeline.  


- We will use this approach LINK_airport_country + LINK_airport_region instead of airport -> region -> country, as we noticed in data exploration there are two rwos in airport table that  refer to region that doesn't exsist in region table `iso_region = 'CF-VR'`, still the country is valid and we have it in country table `iso_country = 'CF'`, so if we link the realtions airport -> region -> country then we are going to lose these 2 rows during JOIN or their country will be NULL eventhouh it is 'CF'  
**Raw Vault Principle: Do not hide quality issues, instead, record them exactly as they are!**  


- For Airports table I decided to create one SAT for it. However, if in the future one column is  regulery chaning from the srourcse then we have to create another SAT  for it. So, for now we go with one SAT to avoid over engineering and our data is slowly changing reference. There is no column that changes every hour or day to the extent that it would justify isolating it on its own SAT  

- I considered that the airport's region and country are not changing. If they are changing I need to remove the unique from HK_airport_ID in LINK_Airport_Region & LINK_Airport_Country and create effectivity satellite to track the active link   
