WITH stg as (
    SELECT 
    ident,
    airport_id,
elevation_ft,
municipality,
scheduled_service,
icao_code,
iata_code,
gps_code,
local_code,
home_link,
wikipedia_link,
keywords,
    airport_type,
    airport_name,
    latitude_deg,
longitude_deg,
continent,
load_date,
record_source
    FROM {{ ref('stg_airports') }}
    WHERE ident IS NOT NULL 
    QUALIFY ROW_NUMBER() OVER (
    PARTITION BY ident
    order by load_date DESC, record_source DESC
) = 1
),

src AS (
    SELECT 
    {{ hash_key(['ident'])}} AS HK_airport_ID,
{{ hash_key(['airport_id', 'elevation_ft', 'municipality', 'scheduled_service', 'icao_code', 'iata_code', 'gps_code', 'local_code', 'home_link', 'wikipedia_link', 'keywords', 'airport_type', 'airport_name', 'latitude_deg', 'longitude_deg', 'continent']) }} AS HASH_DIFF,        airport_id,
elevation_ft,
municipality,
scheduled_service,
icao_code,
iata_code,
gps_code,
local_code,
home_link,
wikipedia_link,
keywords,
    airport_type,
    airport_name,
    latitude_deg,
longitude_deg,
continent,
load_date,
record_source
    FROM stg
)

SELECT * FROM src

{% if is_incremental() %}
WHERE NOT EXISTS(
    SELECT 1 FROM (
        SELECT HK_airport_ID, HASH_DIFF from {{ this }}
        QUALIFY ROW_NUMBER() OVER (
        PARTITION BY HK_airport_ID
        ORDER BY load_date DESC, record_source DESC
) = 1
    ) as t
    WHERE t.HK_airport_ID = src.HK_airport_ID AND t.HASH_DIFF = src.HASH_DIFF
)

{% endif %}