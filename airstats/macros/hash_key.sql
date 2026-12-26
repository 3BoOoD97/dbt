{%- macro hash_key(columns, sort=false) -%}
      {%- if columns|length == 1 %}
            md5( Coalesce( TRIM( UPPER( {{ columns[0] }} ) ), '^^') )
      {%- elif columns|length > 1 %}
            md5(
                  CONCAT(
            {%- for column in columns[:-1] %}
                  Coalesce( TRIM( UPPER( {{ column }} ) ), '^^'), '|',
            {%- if loop.last %}
                  Coalesce( TRIM( UPPER( {{ columns[-1] }} ) ), '^^') )
                  ) 
            {%- endif    -%}
            {%- endfor   -%}
      {%- endif    -%}
{%- endmacro -%}



{%- macro hash_key_int(columns, sort=false) -%}
      {%- if columns|length == 1 %}
            xxhash64( Coalesce( TRIM( UPPER( {{ columns[0] }} ) ), '^^') )
      {%- elif columns|length > 1 %}
            xxhash64(
                  CONCAT(
            {%- for column in columns[:-1] %}
                  Coalesce( TRIM( UPPER( {{ column }} ) ), '^^'), '|',
            {%- if loop.last %}
                  Coalesce( TRIM( UPPER( {{ columns[-1] }} ) ), '^^') )
                  ) 
            {%- endif    -%}
            {%- endfor   -%}
      {%- endif    -%}
{%- endmacro -%}