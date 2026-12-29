-- shared/definitions/30_public_secure_views.sql   (synced to projects/<domain>/sources/definitions/)
{% for db in databases %}
{% for t in db.tables %}
{{ public_secure_view(db.name ~ env_suffix, t) }}
{% endfor %}
{% endfor %}
