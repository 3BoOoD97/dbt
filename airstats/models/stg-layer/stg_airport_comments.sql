

WITH raw_airport_comments AS (
    SELECT * FROM {{ source('raw_airstats', 'raw_airport_comments') }}
)
SELECT 
     id AS comment_id,
    ` "airportIdent"` AS airport_ident,
    ` "date"` AS comment_timestamp,
    ` "memberNickname"` AS member_nickname,
    ` "subject"` AS comment_subject,
    ` "body"` AS comment_body,
    {{ load_date() }} AS load_date,
    '{{ var("record_source_ourairports") }}' AS record_source
FROM raw_airport_comments