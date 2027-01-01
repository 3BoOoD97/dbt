WITH stg AS (
    SELECT 
    frequency_id,
    frequency_type,
    description,
    frequency_mhz,
    load_date,
    record_source
    FROM {{ ref('stg_airport_frequencies')}}
    WHERE frequency_id is not null
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY frequency_id
        order by load_date DESC, record_source DESC
    ) =1
),

src AS (
    SELECT 
    {{hash_key(['frequency_id'])}} AS HK_frequency_ID,
{{ hash_key(['frequency_type', 'description', 'frequency_mhz']) }} AS HASH_DIFF,    frequency_type,
    description,
    frequency_mhz,
    load_date,
    record_source
    FROM stg
)

select * from src


{% if is_incremental() %}
WHERE NOT EXISTS(
    SELECT 1 FROM (
        SELECT HK_Frequency_ID, HASH_DIFF from {{ this}}
         QUALIFY ROW_NUMBER() OVER (
        PARTITION BY HK_Frequency_ID
        order by load_date DESC, record_source DESC
    ) =1
) as t
WHERE t.HK_Frequency_ID = src.HK_Frequency_ID and t.HASH_DIFF = src.HASH_DIFF
)
{% endif %}