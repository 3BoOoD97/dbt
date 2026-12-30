

WITH stg AS(
    SELECT 
    runway_id,
    airport_ident,
    load_date,
    record_source
    FROM {{ ref('stg_runways')}}
    WHERE runway_id IS NOT NULL AND airport_ident IS NOT NULL
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY runway_id, airport_ident
        ORDER BY load_date ASC, record_source ASC
    ) = 1
),

src AS (
    SELECT
    {{hash_key(['runway_id','airport_ident'])}} AS HK_L_air_run,
    {{hash_key(['runway_id'])}} AS HK_runway_ID,
    {{hash_key(['airport_ident'])}} AS HK_airport_ID,
    load_date,
    record_source
    FROM stg
)

SELECT * FROM src


{% if is_incremental() %}
 WHERE NOT EXISTS(
    SELECT 1 FROM {{this}} as t
    WHERE t.HK_L_air_run = src.HK_L_air_run
 )
{% endif %}