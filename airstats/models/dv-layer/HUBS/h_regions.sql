

WITH stg AS (
SELECT 
region_code,
load_date,
record_source
FROM {{ref('stg_regions')}}
WHERE region_code IS NOT NULL
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY region_code
    ORDER BY load_date asc, record_source asc
) =1
),

src AS (
    SELECT
    {{hash_key(['region_code'])}} AS HK_region_ID,
    stg.*
    from stg
)

SELECT * FROM src

{% if is_incremental() %}
WHERE NOT EXISTS(
SELECT 1 FROM {{this}} AS t 
WHERE t.HK_region_ID = src.HK_region_ID
)

{% endif %}
