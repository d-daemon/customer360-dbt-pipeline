WITH eligible AS (
    SELECT
        *,
        CASE
            WHEN product_is_active IS DISTINCT FROM TRUE THEN 'INACTIVE_OR_UNKNOWN_PRODUCT'
            WHEN is_joint IS NULL THEN 'UNKNOWN_OWNERSHIP_TYPE'
            WHEN is_joint AND joint_allowed IS DISTINCT FROM TRUE THEN 'JOINT_NOT_ALLOWED'
            WHEN coalesce(upper(trim(account_status)), '') NOT IN ('ACTIVE', 'INACTIVE', 'DORMANT')
                THEN 'INELIGIBLE_ACCOUNT_STATUS'
            ELSE 'ELIGIBLE'
        END                                 AS holding_eligibility_reason,
    FROM {{ ref('int_unified_holdings') }}
),

assessed AS (
    SELECT
        *,
        CASE
            WHEN holding_eligibility_reason != 'ELIGIBLE' THEN 'INELIGIBLE_HOLDING'
            WHEN
                product_sub_type IN ('CURRENT_ACCOUNT', 'SAVINGS')
                AND last_customer_transaction_date >= cast({{ dbt.dateadd('month', -12, as_of_date()) }} AS DATE)
                AND last_customer_transaction_date <= {{ as_of_date() }}
                THEN 'RECENT_CUSTOMER_TRANSACTION'
            WHEN
                product_sub_type IN ('CURRENT_ACCOUNT', 'SAVINGS', 'MORTGAGE', 'PERSONAL_LOAN')
                AND balance > 0 THEN 'POSITIVE_BALANCE'
            WHEN
                product_sub_type IN ('EWALLET', 'CREDIT_CARD')
                AND last_customer_transaction_date >= cast({{ dbt.dateadd('month', -12, as_of_date()) }} AS DATE)
                AND last_customer_transaction_date <= {{ as_of_date() }}
                THEN 'RECENT_CUSTOMER_TRANSACTION'
            WHEN product_sub_type = 'PENSION' THEN 'PENSION'
            WHEN
                product_sub_type IN ('BOND', 'STRUCTURED_PRODUCT')
                AND maturity_date >= {{ as_of_date() }} AND market_value > 0
                THEN 'UNMATURED_POSITIVE_MARKET_VALUE'
            WHEN product_sub_type IN ('EQUITY', 'UNIT_TRUST') AND market_value > 0
                THEN 'POSITIVE_MARKET_VALUE'
            WHEN
                product_sub_type IN ('LIFE_INSURANCE', 'GENERAL_INSURANCE')
                AND upper(trim(policy_status)) = 'ACTIVE' AND maturity_date >= {{ as_of_date() }}
                THEN 'ACTIVE_UNMATURED_POLICY'
            WHEN product_sub_type NOT IN (
                'CURRENT_ACCOUNT', 'SAVINGS', 'MORTGAGE', 'PERSONAL_LOAN',
                'EWALLET', 'CREDIT_CARD', 'PENSION', 'BOND', 'EQUITY',
                'UNIT_TRUST', 'STRUCTURED_PRODUCT', 'LIFE_INSURANCE', 'GENERAL_INSURANCE'
            ) OR product_sub_type IS NULL THEN 'UNSUPPORTED_PRODUCT'
            ELSE 'NO_QUALIFYING_ACTIVITY'
        END                                 AS activity_reason
    FROM eligible
)

SELECT
    *,
    holding_eligibility_reason = 'ELIGIBLE' AS is_eligible_holding,
    activity_reason NOT IN ('INELIGIBLE_HOLDING', 'UNSUPPORTED_PRODUCT', 'NO_QUALIFYING_ACTIVITY')
        AS is_active_holding,
FROM assessed;
