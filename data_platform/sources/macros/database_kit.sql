{# shared/macros/database_kit.sql   (synced to projects/<domain>/sources/macros/)
   Database, the three standard schemas, database roles and the container-level access model. #}
{% macro db_containers(dbn, comment, retention_days) %}
DEFINE DATABASE {{ dbn }}
  DATA_RETENTION_TIME_IN_DAYS = {{ retention_days }}
  COMMENT = '{{ comment }}';
 
DEFINE SCHEMA {{ dbn }}.PRIVATE WITH MANAGED ACCESS
  COMMENT = 'Raw landing from S3. Restricted to SYSADMIN and {{ dbn }}_ADMIN';
DEFINE SCHEMA {{ dbn }}.PUBLIC
  COMMENT = 'Secure views for consumers';          -- manages the auto-created PUBLIC schema
DEFINE SCHEMA {{ dbn }}.SHARED
  COMMENT = 'Secure views published through Secure Data Sharing';
{% endmacro %}
 
{% macro db_access_model(dbn) %}
DEFINE DATABASE ROLE {{ dbn }}.DB_ADMIN COMMENT = 'Object privileges for {{ dbn }}_ADMIN';
DEFINE DATABASE ROLE {{ dbn }}.DB_RO    COMMENT = 'Object privileges for {{ dbn }}_RO';
 
GRANT DATABASE ROLE {{ dbn }}.DB_RO    TO DATABASE ROLE {{ dbn }}.DB_ADMIN;
GRANT DATABASE ROLE {{ dbn }}.DB_ADMIN TO ROLE {{ dbn }}_ADMIN;
GRANT DATABASE ROLE {{ dbn }}.DB_RO    TO ROLE {{ dbn }}_RO;
 
-- Admin: all privileges on the database and on all three schemas
GRANT ALL PRIVILEGES ON DATABASE {{ dbn }}         TO DATABASE ROLE {{ dbn }}.DB_ADMIN;
GRANT ALL PRIVILEGES ON SCHEMA   {{ dbn }}.PRIVATE TO DATABASE ROLE {{ dbn }}.DB_ADMIN;
GRANT ALL PRIVILEGES ON SCHEMA   {{ dbn }}.PUBLIC  TO DATABASE ROLE {{ dbn }}.DB_ADMIN;
GRANT ALL PRIVILEGES ON SCHEMA   {{ dbn }}.SHARED  TO DATABASE ROLE {{ dbn }}.DB_ADMIN;
 
-- Read-only: can reach the PUBLIC schema and nothing else
GRANT USAGE ON DATABASE {{ dbn }}        TO DATABASE ROLE {{ dbn }}.DB_RO;
GRANT USAGE ON SCHEMA   {{ dbn }}.PUBLIC TO DATABASE ROLE {{ dbn }}.DB_RO;
{% endmacro %}
