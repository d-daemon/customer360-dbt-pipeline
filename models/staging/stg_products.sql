SELECT
    *,
FROM {{ ref('ref_product') }}
WHERE
    effective_from_date <= {{ as_of_date() }}
    AND (effective_to_date IS NULL OR effective_to_date > {{ as_of_date() }});
