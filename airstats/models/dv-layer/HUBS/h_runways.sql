WITH stg AS (
    SELECT
        runway_id,
        load_date,
        record_source
    FROM {{ ref('stg_runways') }}
    WHERE runway_id IS NOT NULL
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY runway_id
        ORDER BY load_date ASC, record_source ASC
    ) = 1
),

src AS (
    SELECT
        {{ hash_key(['runway_id']) }} AS HK_runway_ID,
        stg.*
    FROM stg
)

SELECT * FROM src

{% if is_incremental() %}
WHERE NOT EXISTS (
    SELECT 1
    FROM {{ this }} AS t
    WHERE t.HK_runway_ID = src.HK_runway_ID
)
{% endif %}