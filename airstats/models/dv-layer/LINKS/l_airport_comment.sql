
WITH stg AS(
    SELECT 
    comment_id,
    airport_ident,
    load_date,
    record_source
    FROM {{ ref('stg_airport_comments')}}
    WHERE airport_ident IS NOT NULL AND comment_id IS NOT NULL
    QUALIFY ROW_NUMBER() OVER ( 
    PARTITION BY comment_id, airport_ident
    ORDER BY load_date ASC,  record_source ASC
    ) = 1
),

src AS(
    SELECT 
    {{hash_key(['comment_id','airport_ident'])}} AS HK_L_air_comm,
    {{hash_key(['comment_id'])}} AS HK_comment_ID,
    {{hash_key(['airport_ident'])}} AS HK_airport_ID,
     load_date,
    record_source
    FROM stg
)

SELECT * FROM src

{% if is_incremental() %}
WHERE NOT EXISTS(
    SELECT 1 FROM {{this}} AS t
    WHERE t.HK_L_air_comm = src.HK_L_air_comm
)
{% endif %}

    

