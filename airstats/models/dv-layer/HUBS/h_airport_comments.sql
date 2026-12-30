
WITH stg as (
    select
    comment_id,
    load_date,
    record_source
    FROM {{ref('stg_airport_comments')}} 
    WHERE comment_id IS NOT NULL 
    QUALIFY ROW_NUMBER() OVER ( /* To add distinct comment_id only by keeping the earliest record per comment_id*/
        PARTITION BY comment_id
        ORDER BY load_date ASC,  record_source ASC
    ) = 1
),
/* We checked that we don't have any duplicated comment_ids. Still, we can't gurentee that the src would never add any duplicates
 and in case if we want to add another srcs and join them we avoid any id duplications */

 src AS (
SELECT
{{ hash_key(['comment_id']) }} AS HK_comment_ID,
stg.*
FROM stg
) 

SELECT * FROM src

{% if is_incremental() %}
	WHERE NOT EXISTS (
        SELECT  1  FROM {{ this }} AS t 
        WHERE t.HK_comment_ID = src.HK_comment_ID
        ) 
{% endif %}