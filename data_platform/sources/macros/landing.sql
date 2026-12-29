{# shared/macros/landing.sql   (synced to projects/<domain>/sources/macros/)
   S3 landing zone in PRIVATE: stage + file format per database; table + pipe + private view per feed. #}
{% macro private_landing_zone(dbn, s3_bucket, s3_folder, storage_integration) %}
DEFINE FILE FORMAT {{ dbn }}.PRIVATE.FF_JSON
  TYPE = JSON
  STRIP_OUTER_ARRAY = TRUE
 COMMENT = 'JSON files from S3 (outer array stripped: one row per record)';
 
DEFINE STAGE {{ dbn }}.PRIVATE.STG_S3_LANDING
  URL = '{{ s3_bucket }}/{{ s3_folder }}/'
  STORAGE_INTEGRATION = {{ storage_integration }}
  FILE_FORMAT = {{ dbn }}.PRIVATE.FF_JSON
  DIRECTORY = (ENABLE = TRUE)
  COMMENT = 'S3 landing folder for {{ dbn }} (credentials via storage integration, never inline)';
 
GRANT USAGE ON FILE FORMAT {{ dbn }}.PRIVATE.FF_JSON        TO DATABASE ROLE {{ dbn }}.DB_ADMIN;
GRANT USAGE ON STAGE       {{ dbn }}.PRIVATE.STG_S3_LANDING TO DATABASE ROLE {{ dbn }}.DB_ADMIN;
{% endmacro %}
 
{% macro landing_table(dbn, t) %}
DEFINE TABLE {{ dbn }}.PRIVATE.STG_{{ t.name }} (
    RAW                  VARIANT       NOT NULL,
    _SOURCE_FILE         VARCHAR,
    _SOURCE_ROW          NUMBER(38,0),
    _FILE_LAST_MODIFIED  TIMESTAMP_NTZ,
    _LOADED_AT           TIMESTAMP_LTZ DEFAULT CURRENT_TIMESTAMP()
)
CHANGE_TRACKING = TRUE
COMMENT = 'Raw {{ t.name }} records landed from S3 by PIPE_{{ t.name }}';
 
GRANT ALL PRIVILEGES ON TABLE {{ dbn }}.PRIVATE.STG_{{ t.name }} TO DATABASE ROLE {{ dbn }}.DB_ADMIN;
{% endmacro %}
 
{% macro landing_pipe(dbn, t) %}
DEFINE PIPE {{ dbn }}.PRIVATE.PIPE_{{ t.name }}
  AUTO_INGEST = TRUE
  COMMENT = 'Loads {{ t.s3_prefix }} into STG_{{ t.name }}. COPY body is immutable: rename the pipe to change it'
AS
COPY INTO {{ dbn }}.PRIVATE.STG_{{ t.name }} (RAW, _SOURCE_FILE, _SOURCE_ROW, _FILE_LAST_MODIFIED)
FROM (
    SELECT $1, METADATA$FILENAME, METADATA$FILE_ROW_NUMBER, METADATA$FILE_LAST_MODIFIED
    FROM @{{ dbn }}.PRIVATE.STG_S3_LANDING/{{ t.s3_prefix }}
)
FILE_FORMAT = (FORMAT_NAME = '{{ dbn }}.PRIVATE.FF_JSON')
PATTERN = '.*[.]json([.]gz)?';
 
GRANT MONITOR, OPERATE ON PIPE {{ dbn }}.PRIVATE.PIPE_{{ t.name }} TO DATABASE ROLE {{ dbn }}.DB_ADMIN;
{% endmacro %}


