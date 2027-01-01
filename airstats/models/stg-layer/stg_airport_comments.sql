WITH raw_airport_comments AS (
    SELECT * FROM {{ source('raw_airstats', 'raw_airport_comments') }}
)

SELECT 
    id AS comment_id,
    ` "threadRef"` AS thread_ref,
    UPPER(TRIM(CAST(` "airportIdent"` AS STRING))) AS airport_ident,
    ` "date"` AS comment_date, 
    NULLIF(TRIM(` "memberNickname"`), '') AS member_nickname,
    NULLIF(TRIM(` "subject"`), '') AS subject,
    NULLIF(` "body"`, '') AS body,
    {{ load_date() }} AS load_date,
    '{{ var("record_source_ourairports") }}' AS record_source
FROM raw_airport_comments