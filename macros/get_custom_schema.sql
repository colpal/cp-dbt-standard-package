{% macro generate_schema_name(custom_schema_name, node) -%}

    {%- if (custom_schema_name is none or custom_schema_name | trim == '') -%}
        {%- if node.package_name == 'dbt_project_evaluator' -%}
            {# Force dbt_project_evaluator nodes (models + seeds) to UTIL_COMMON when no
               schema is explicitly configured. The CI script injects +schema at build time,
               but this macro guards the compile step that runs before that injection. #}
            {{- 'UTIL_COMMON' -}}
        {%- elif node.resource_type in ['seed', 'snapshot', 'model'] 
            and node.config.materialized != 'ephemeral' 
            and node.package_name == project_name %}
                {{ exceptions.raise_compiler_error("Missing `schema` config on dbt " ~ node.resource_type ~ " named: " ~ node.package_name ~ "." ~ node.name) }}
        {%- endif -%}
    {%- else -%}
        {{- custom_schema_name | trim -}}
    {%- endif -%}

{%- endmacro %}