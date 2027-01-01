WITH stg AS (
    SELECT 
    comment_id,
    thread_ref,
    comment_date,
    member_nickname,
    subject,
    body,
    load_date,
    record_source
    FROM {{ ref('stg_airport_comments') }}
    WHERE comment_id IS NOT NULL 
    QUALIFY ROW_NUMBER() OVER (
    PARTITION BY comment_id
    ORDER BY load_date DESC, record_source DESC
) = 1
),

src AS (
    SELECT 
    {{ hash_key(['comment_id'])}} AS HK_comment_ID,
    {{ hash_key(['thread_ref','comment_date', 'member_nickname', 'subject', 'body']) }} AS HASH_DIFF,
    thread_ref,
    comment_date,
    member_nickname,
    subject,
    body,
    load_date,
    record_source
    FROM stg 
)

SELECT * FROM src

{% if is_incremental() %}
WHERE NOT EXISTS(
    SELECT 1 FROM(
        SELECT HK_comment_ID, HASH_DIFF FROM {{ this }}
    QUALIFY ROW_NUMBER() OVER (
    PARTITION BY HK_comment_ID
    ORDER BY load_date DESC, record_source DESC
    ) = 1
) AS t
WHERE t.HK_comment_ID = src.HK_comment_ID AND t.HASH_DIFF = src.HASH_DIFF
)
{% endif %}