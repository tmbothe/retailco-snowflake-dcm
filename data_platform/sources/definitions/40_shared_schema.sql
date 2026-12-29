-- shared/definitions/40_shared_schema.sql   (synced to projects/<domain>/sources/definitions/)
{% for db in databases %}
{% for t in db.tables if t.share %}
{{ shared_secure_view(db.name ~ env_suffix, t) }}
{% endfor %}
{% endfor %}