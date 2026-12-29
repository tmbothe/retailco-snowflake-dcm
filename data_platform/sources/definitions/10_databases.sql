-- shared/definitions/10_databases.sql   (synced to projects/<domain>/sources/definitions/)
{% for db in databases %}
{{ db_containers(db.name ~ env_suffix, db.comment, retention_days) }}
{{ db_access_model(db.name ~ env_suffix) }}
{% endfor %}
