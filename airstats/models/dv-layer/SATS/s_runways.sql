WITH stg AS(
SELECT 
runway_id,
length_ft,
width_ft,
surface,
lighted,
closed,
le_ident,
le_latitude_deg,
le_longitude_deg,
le_elevation_ft,
le_heading_degT,
le_displaced_threshold_ft,
he_ident,
he_latitude_deg,
he_longitude_deg,
he_elevation_ft,
he_heading_degT,
he_displaced_threshold_ft,
load_date,
record_source
FROM  {{ ref('stg_runways')}}
WHERE runway_id IS NOT NULL 
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY runway_id
    order by load_date DESC, record_source DESC
) = 1
),

src AS (
    SELECT 
    {{ hash_key(['runway_id'])}} AS HK_runway_ID,
    {{ hash_key(['length_ft', 'width_ft', 'surface', 'lighted', 'closed', 'le_ident', 'le_latitude_deg', 'le_longitude_deg', 'le_elevation_ft', 'le_heading_degT', 'le_displaced_threshold_ft', 'he_ident', 'he_latitude_deg', 'he_longitude_deg', 'he_elevation_ft', 'he_heading_degT', 'he_displaced_threshold_ft']) }} AS HASH_DIFF,
    length_ft,
width_ft,
surface,
lighted,
closed,
le_ident,
le_latitude_deg,
le_longitude_deg,
le_elevation_ft,
le_heading_degT,
le_displaced_threshold_ft,
he_ident,
he_latitude_deg,
he_longitude_deg,
he_elevation_ft,
he_heading_degT,
he_displaced_threshold_ft,
load_date,
record_source
    FROM stg
)

SELECT * FROM src


 {% if is_incremental() %}
 WHERE NOT EXISTS (
SELECT 1 FROM(
    SELECT HK_runway_ID, HASH_DIFF FROM {{ this }}
    QUALIFY ROW_NUMBER() OVER (
    PARTITION BY HK_runway_ID
    ORDER BY load_date DESC, record_source DESC
    ) =1
) as t
WHERE t.HK_runway_ID = src.HK_runway_ID AND t.HASH_DIFF = src.HASH_DIFF
 )

{% endif %}