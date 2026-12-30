

WITH stg AS(
    SELECT
    frequency_id,
    airport_ident,
    load_date,
    record_source
    FROM {{ ref('stg_airport_frequencies')}}
    WHERE frequency_id IS NOT NULL AND airport_ident IS NOT NULL 
    QUALIFY ROW_NUMBER() OVER ( 
        PARTITION BY frequency_id, airport_ident
        ORDER BY load_date ASC,  record_source ASC
    ) =1
),

src AS(
    SELECT
    {{hash_key(['frequency_id','airport_ident'])}} AS HK_L_air_freq,
    {{hash_key(['frequency_id'])}} AS HK_frequency_ID,
    {{hash_key(['airport_ident'])}} AS HK_airport_ID,
    load_date,
    record_source
    from stg
)

SELECT * FROM src


{% if is_incremental() %}
WHERE NOT EXISTS(
SELECT 1 FROM {{this}} as t
WHERE t.HK_L_air_freq = src.HK_L_air_freq
)

{% endif %}