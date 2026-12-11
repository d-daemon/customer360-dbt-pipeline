WITH assessed AS (
    SELECT
        *,
        CASE
            WHEN nullif(trim(real_id), '') IS NULL THEN 'MISSING_REAL_ID'
            WHEN date_of_birth IS NULL OR date_of_birth > cast({{ dbt.dateadd('year', -18, as_of_date()) }} AS DATE)
                THEN 'UNDERAGE_OR_UNKNOWN'
            WHEN deceased_indicator IS DISTINCT FROM FALSE THEN 'DECEASED_OR_UNKNOWN'
            WHEN coalesce(upper(trim(bank_sector)), '') != 'RETAIL' THEN 'NON_RETAIL_OR_UNKNOWN'
            WHEN coalesce(upper(trim(customer_type)), '') NOT IN ('INDIVIDUAL', 'SHELL_COMPANY')
                THEN 'INELIGIBLE_TYPE'
            WHEN customer_exit_date <= {{ as_of_date() }} THEN 'EXITED'
            ELSE 'ELIGIBLE'
        END                                  AS customer_eligibility_reason
    FROM {{ ref('stg_customers') }}
)

SELECT
    *,
    customer_eligibility_reason = 'ELIGIBLE' AS is_retail_customer,
FROM assessed;
