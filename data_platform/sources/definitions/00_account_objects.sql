--definition files only loop over the project's databases list and call macros, so they are identical in every project

{% for db in databases %}
{{ db_account_objects(db.name ~ env_suffix, wh_size, wh_auto_suspend) }}
{% endfor %}
