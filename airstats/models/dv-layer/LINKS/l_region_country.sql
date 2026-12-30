

WITH stg AS (
    SELECT 
    region_code,
    iso_country,
    load_date,
    record_source
    FROM {{ ref('stg_regions')}}
    WHERE region_code IS NOT NULL AND iso_country IS NOT NULL
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY region_code, iso_country
        ORDER BY load_date ASC, record_source ASC
    ) =1
),

src AS (
    SELECT 
    {{hash_key(['region_code', 'iso_country'])}} AS HK_L_reg_count,
    {{hash_key(['region_code'])}} AS HK_region_ID,
    {{hash_key(['iso_country'])}} AS HK_country_ID,
    load_date,
    record_source
    FROM stg
)

SELECT * FROM src

{% if is_incremental() %}
WHERE NOT EXISTS(
    SELECT 1 FROM {{this}} as t
    WHERE t.HK_L_reg_count = src.HK_L_reg_count
)

{% endif %}

