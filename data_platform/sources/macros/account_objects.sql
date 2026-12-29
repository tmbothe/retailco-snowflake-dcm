{# shared/macros/account_objects.sql   (synced to projects/<domain>/sources/macros/)
   Functional account roles and a dedicated warehouse for one database. #}
{% macro db_account_objects(dbn, wh_size, wh_auto_suspend) %}
DEFINE ROLE {{ dbn }}_ADMIN COMMENT = 'All privileges on {{ dbn }} and its warehouse';
DEFINE ROLE {{ dbn }}_RO    COMMENT = 'Read-only access to {{ dbn }}.PUBLIC secure views';
 
GRANT ROLE {{ dbn }}_RO    TO ROLE {{ dbn }}_ADMIN;   -- admins can read what readers read
GRANT ROLE {{ dbn }}_ADMIN TO ROLE SYSADMIN;          -- SYSADMIN sits above every database admin
 
DEFINE WAREHOUSE {{ dbn }}_WH
  WITH WAREHOUSE_SIZE = '{{ wh_size }}'
       AUTO_SUSPEND = {{ wh_auto_suspend }}
       AUTO_RESUME = TRUE
       INITIALLY_SUSPENDED = TRUE
       COMMENT = 'Dedicated compute for {{ dbn }}';
 
GRANT ALL PRIVILEGES ON WAREHOUSE {{ dbn }}_WH TO ROLE {{ dbn }}_ADMIN;
GRANT USAGE          ON WAREHOUSE {{ dbn }}_WH TO ROLE {{ dbn }}_RO;
{% endmacro %}
