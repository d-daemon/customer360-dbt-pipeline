{% macro latest_snapshot(seed_name, key_columns) %}
select * exclude (snapshot_rank)
from (
    select *,
        row_number() over (
            partition by {{ key_columns | join(', ') }}
            order by image_date desc
        ) as snapshot_rank
    from {{ ref(seed_name) }}
    where image_date <= {{ as_of_date() }}
)
where snapshot_rank = 1
{% endmacro %}
