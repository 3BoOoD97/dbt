with stg as (
    select
    region_code,
    region_id,
    local_code,
    region_name,
    continent,
    wikipedia_link,
    keywords,
    load_date,
    record_source
    from {{ ref("stg_regions") }}
    where region_code IS NOT NULL
    QUALIFY ROW_NUMBER() OVER (
    PARTITION BY region_code
    ORDER BY load_date desc, record_source desc
) =1
),

 src AS(
    SELECT 
    {{hash_key(['region_code'])}} AS HK_region_ID,
    {{hash_key(['region_id', 'local_code', 'region_name', 'continent', 'wikipedia_link', 'keywords'])}} AS HASH_DIFF,
    region_id,
    local_code,
    region_name,
    continent,
    wikipedia_link,
    keywords,
    load_date,
    record_source
    FROM stg
)

SELECT * FROM src 

{% if is_incremental() %}
WHERE NOT EXISTS (
    SELECT 1 FROM (
        SELECT HK_region_ID, HASH_DIFF
        FROM {{ this }}
        QUALIFY ROW_NUMBER() OVER (
            PARTITION BY HK_region_ID
            ORDER BY load_date DESC, record_source desc
        ) = 1
    ) AS t
    WHERE t.HK_region_ID = src.HK_region_ID
    AND t.HASH_DIFF = src.HASH_DIFF
)

{% endif %}