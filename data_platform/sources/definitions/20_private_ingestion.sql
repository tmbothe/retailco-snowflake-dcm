-- shared/definitions/20_private_ingestion.sql   (synced to projects/<domain>/sources/definitions/)
{% for db in databases %}
{{ private_landing_zone(db.name ~ env_suffix, s3_bucket, db.s3_folder, storage_integration) }}
{% for t in db.tables %}
{{ landing_table(db.name ~ env_suffix, t) }}
{{ landing_pipe(db.name ~ env_suffix, t) }}
{{ private_typed_view(db.name ~ env_suffix, t) }}
{% endfor %}
{% endfor %}
