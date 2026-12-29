{# shared/macros/views.sql   (synced to projects/<domain>/sources/macros/)
   Private typed view (parse + de-duplicate) and the secure views built on it. #}
{% macro private_typed_view(dbn, t) %}
DEFINE VIEW {{ dbn }}.PRIVATE.VW_{{ t.name }}
  COMMENT = 'Typed, de-duplicated {{ t.name }}: latest record per {{ t.key }}'
AS
SELECT
{%- for c in t.columns %}
    RAW:{{ c.path }}::{{ c.type }} AS {{ c.name }},
{%- endfor %}
    _SOURCE_FILE,
    _LOADED_AT
FROM {{ dbn }}.PRIVATE.STG_{{ t.name }}
QUALIFY ROW_NUMBER() OVER (PARTITION BY {{ t.key }} ORDER BY _LOADED_AT DESC) = 1;
 
GRANT ALL PRIVILEGES ON VIEW {{ dbn }}.PRIVATE.VW_{{ t.name }} TO DATABASE ROLE {{ dbn }}.DB_ADMIN;
{% endmacro %}
 
{% macro _business_columns(t) %}
{%- for c in t.columns if c.public %}
    {{ c.name }}{{ "," if not loop.last }}
{%- endfor %}
{% endmacro %}
 
{% macro public_secure_view(dbn, t) %}
DEFINE SECURE VIEW {{ dbn }}.PUBLIC.{{ t.name }}
  COMMENT = 'Consumer view of {{ t.name }} (sensitive columns excluded)'
AS
SELECT {{ _business_columns(t) }}
FROM {{ dbn }}.PRIVATE.VW_{{ t.name }};
 
GRANT ALL PRIVILEGES ON VIEW {{ dbn }}.PUBLIC.{{ t.name }} TO DATABASE ROLE {{ dbn }}.DB_ADMIN;
GRANT SELECT         ON VIEW {{ dbn }}.PUBLIC.{{ t.name }} TO DATABASE ROLE {{ dbn }}.DB_RO;
{% endmacro %}
 
{% macro shared_secure_view(dbn, t) %}
DEFINE SECURE VIEW {{ dbn }}.SHARED.{{ t.name }}
  COMMENT = 'Shareable view of {{ t.name }} for Secure Data Sharing'
AS
SELECT {{ _business_columns(t) }}
FROM {{ dbn }}.PRIVATE.VW_{{ t.name }};
 
GRANT ALL PRIVILEGES ON VIEW {{ dbn }}.SHARED.{{ t.name }} TO DATABASE ROLE {{ dbn }}.DB_ADMIN;
{% endmacro %}
