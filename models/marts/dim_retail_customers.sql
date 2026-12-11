WITH holding_summary AS (
    SELECT
        customer_id,
        count(*) FILTER (WHERE is_eligible_holding)                                 AS eligible_holding_count,
        count(*) FILTER (WHERE is_active_holding)                                   AS active_holding_count,
        count(DISTINCT product_family) FILTER (WHERE is_active_holding)             AS active_product_family_count,
        count(*) FILTER (WHERE is_active_holding AND product_family = 'DEPOSIT')    AS active_deposit_count,
        count(*) FILTER (WHERE is_active_holding AND product_family = 'LENDING')    AS active_loan_count,
        count(*) FILTER (WHERE is_active_holding AND product_family = 'CARD')       AS active_card_count,
        count(*) FILTER (WHERE is_active_holding AND product_family = 'EWALLET')    AS active_wallet_count,
        count(*) FILTER (WHERE is_active_holding AND product_family = 'PENSION')    AS active_pension_count,
        count(*) FILTER (WHERE is_active_holding AND product_family = 'INVESTMENT') AS active_investment_count,
        count(*) FILTER (WHERE is_active_holding AND product_family = 'INSURANCE')  AS active_insurance_count,
    FROM {{ ref('fct_customer_product_holdings') }}
    GROUP BY customer_id
)

SELECT
    {{ as_of_date() }}                                                              AS as_of_date,
    customer.customer_id,
    customer.real_id,
    customer.first_name,
    customer.last_name,
    customer.customer_type,
    customer.country_of_residence,
    customer.customer_join_date,
    coalesce(summary.eligible_holding_count, 0)                                     AS eligible_holding_count,
    coalesce(summary.active_holding_count, 0)                                       AS active_holding_count,
    coalesce(summary.active_holding_count, 0) > 0                                   AS is_active_customer,
    coalesce(summary.active_product_family_count, 0)                                AS active_product_family_count,
    coalesce(summary.active_deposit_count, 0)                                       AS active_deposit_count,
    coalesce(summary.active_loan_count, 0)                                          AS active_loan_count,
    coalesce(summary.active_card_count, 0)                                          AS active_card_count,
    coalesce(summary.active_wallet_count, 0)                                        AS active_wallet_count,
    coalesce(summary.active_pension_count, 0)                                       AS active_pension_count,
    coalesce(summary.active_investment_count, 0)                                    AS active_investment_count,
    coalesce(summary.active_insurance_count, 0)                                     AS active_insurance_count,
FROM {{ ref('int_customer_eligibility') }}                                          AS customer
LEFT JOIN holding_summary                                                           AS summary
ON customer.customer_id = summary.customer_id
WHERE customer.is_retail_customer;
