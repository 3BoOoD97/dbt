With stg as (
    SELECT
    country_code,
    country_id,
    country_name,
    continent,
    wikipedia_link,
    keywords,
    load_date,
    record_source
    FROM {{ ref('stg_countries')}}
    WHERE country_code IS NOT NULL
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY country_code
        ORDER BY load_date DESC, record_source DESC
) =1
),

src AS (
    SELECT
    {{hash_key(['country_code'])}} as HK_country_ID,
    {{hash_key(['country_id', 'country_name', 'continent', 'wikipedia_link', 'keywords'])}} as HASH_DIFF,
    country_id,
    country_name,
    continent,
    wikipedia_link,
    keywords,
    load_date,
    record_source
    from stg
)

select * from src


{% if is_incremental() %}
WHERE NOT EXISTS (
    SELECT 1 FROM (
SELECT HK_country_ID, HASH_DIFF FROM {{ this }}
QUALIFY ROW_NUMBER() OVER (
      PARTITION BY HK_country_ID
        ORDER BY load_date DESC, record_source DESC
) =1
) AS t
WHERE t.HK_country_ID = src.HK_country_ID AND t.HASH_DIFF= src.HASH_DIFF
)
{% endif %}