SELECT
    {{ as_of_date() }}                                                   AS as_of_date,
    holdings.*,
    coalesce(customer.is_retail_customer, FALSE)                         AS is_retail_customer,
    coalesce(customer.customer_eligibility_reason, 'CUSTOMER_NOT_FOUND') AS customer_eligibility_reason,
FROM {{ ref('int_product_holding_status') }}                             AS holdings
LEFT JOIN {{ ref('int_customer_eligibility') }}                          AS customer
ON holdings.customer_id = customer.customer_id;
