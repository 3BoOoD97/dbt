

WITH stg AS (
    SELECT
    frequency_id,
    load_date,
    record_source
    FROM {{ref('stg_airport_frequencies')}}
    WHERE frequency_id IS NOT NULL
     QUALIFY ROW_NUMBER() OVER (
        PARTITION BY frequency_id
        ORDER BY load_date ASC, record_source ASC
     ) =1
),

 src AS (
    SELECT 
    {{hash_key(['frequency_id'])}} AS HK_Frequency_ID,
    stg.*
    from stg
 )
 SELECT * FROM src

 {% if is_incremental() %}
 WHERE NOT EXISTS (
    SELECT 1 FROM {{ this }} as t
    WHERE t.HK_Frequency_ID = src.HK_Frequency_ID
 )

 {% endif %}