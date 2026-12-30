

WITH stg AS (
    SELECT 
    ident,
    iso_region,
    load_date,
    record_source
    FROM {{ ref('stg_airports')}}
    WHERE ident IS NOT NULL AND iso_region IS NOT NULL
    QUALIFY ROW_NUMBER() OVER ( 
        PARTITION BY ident, iso_region
        ORDER BY load_date ASC, record_source ASC
) = 1
),

src AS(
    SELECT
    {{hash_key(['ident','iso_region'])}} AS HK_L_air_reg,
     {{hash_key(['iso_region'])}} AS HK_region_ID,
    {{hash_key(['ident'])}} AS HK_airport_ID,
    load_date,
    record_source
    FROM stg
)

SELECT * FROM src 

{% if is_incremental() %}
 WHERE NOT EXISTS(
    SELECT 1 FROM {{this}} as t
    WHERE t.HK_L_air_reg = src.HK_L_air_reg
 )
 
{% endif %}