{%- macro load_date() -%}
    current_timestamp()
{%- endmacro -%}

{%- macro load_enddate() -%}
    CAST(NULL as timestamp) 
{%- endmacro -%}
