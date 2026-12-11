WITH bank_activity AS (
    SELECT
        account_number,
        max(cast(transaction_timestamp AS DATE))  AS last_customer_transaction_date,
    FROM {{ ref('stg_transactions') }}
    WHERE
        customer_initiated_indicator = TRUE
        AND upper(trim(transaction_status)) = 'POSTED'
        AND cast(transaction_timestamp AS DATE) <= {{ as_of_date() }}
    GROUP BY account_number
),

wallet_activity AS (
    SELECT
        wallet_account_id,
        max(cast(transaction_timestamp AS DATE))  AS last_customer_transaction_date,
    FROM {{ ref('stg_wallet_transactions') }}
    WHERE
        customer_initiated_indicator = TRUE
        AND upper(trim(transaction_status)) = 'COMPLETED'
        AND cast(transaction_timestamp AS DATE) <= {{ as_of_date() }}
    GROUP BY wallet_account_id
),

holdings AS (
    SELECT
        ownership.customer_id,
        'BANK'                                    AS source_system,
        cast(account.account_number AS VARCHAR)   AS holding_id,
        account.product_code,
        account.account_status,
        account.joint_account_indicator           AS is_joint,
        account.balance,
        account.currency_code,
        account.market_value,
        account.maturity_date,
        account.policy_status,
        activity.last_customer_transaction_date,
    FROM {{ ref('stg_accounts') }}                AS account
    INNER JOIN {{ ref('stg_account_ownership') }} AS ownership
    ON account.account_number = ownership.account_number
    LEFT JOIN bank_activity                       AS activity
    ON account.account_number = activity.account_number
    WHERE
        upper(trim(ownership.ownership_role)) IN ('PRIMARY_OWNER', 'JOINT_OWNER')
        AND (ownership.account_open_date IS NULL OR ownership.account_open_date <= {{ as_of_date() }})
        AND (ownership.account_close_date IS NULL OR ownership.account_close_date > {{ as_of_date() }})

    UNION ALL

    SELECT
        customer.customer_id,
        'EWALLET'                                 AS source_system,
        cast(wallet.wallet_account_id AS VARCHAR) AS holding_id,
        wallet.product_code,
        wallet.account_status,
        FALSE                                     AS is_joint,
        wallet.ledger_balance                     AS balance,
        wallet.currency_code,
        cast(NULL AS DECIMAL(18, 2))              AS market_value,
        cast(NULL AS DATE)                        AS maturity_date,
        cast(NULL AS VARCHAR)                     AS policy_status,
        activity.last_customer_transaction_date,
    FROM {{ ref('stg_wallet_accounts') }}         AS wallet
    INNER JOIN {{ ref('stg_wallet_customers') }}  AS customer
    ON wallet.wallet_customer_id = customer.wallet_customer_id
    LEFT JOIN wallet_activity                     AS activity
    ON wallet.wallet_account_id = activity.wallet_account_id
    WHERE customer.customer_id IS NOT NULL
)

SELECT
    holdings.*,
    product.product_name,
    product.product_family,
    product.product_sub_type,
    product.active_indicator                      AS product_is_active,
    product.joint_allowed_indicator               AS joint_allowed,
FROM holdings
LEFT JOIN {{ ref('stg_products') }}               AS product
ON holdings.product_code = product.product_code;
