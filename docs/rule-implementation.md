# Rule implementation

This demo applies the [business rules manual](business-rules.md) as follows.
All rules use the assessment date (`as_of_date`).

## Customer eligibility

A retail customer must:

- Have a nonblank `real_id` and be at least 18, including shell companies.
- Be explicitly not deceased.
- Have sector `RETAIL` and type `INDIVIDUAL` or `SHELL_COMPANY`.
- Not have exited the bank on or before the assessment date.

A missing birth date or deceased flag makes the customer ineligible. A null
exit date means no exit is recorded.

Make the assumption that the source of records (i.e., the bank's system)
only provides records, but doesn't apply business-level logic (e.g.,
whether a customer is considered active). **This demo defines an active
customer as an eligible customer with at least one active, eligible holding.**
Eligible customers without an active holding remain in the customer table.

## Holding eligibility

A holding must have an active product code and account status `ACTIVE`,
`INACTIVE`, or `DORMANT`. A joint holding also requires a product that permits
joint ownership. An unknown product, joint indicator, or required joint
permission makes the holding ineligible. Product activity is based on
`active_indicator`, not whether the product is open to new customers.

Only current `PRIMARY_OWNER` and `JOINT_OWNER` roles count. Ownership starts on
its open date and ends on its close date. Each joint owner receives the
holding's activity, even when another customer initiated the transaction.
Wallets have one owner and count only when linked to a core customer. Wallet
KYC and profile status are not additional rules.

## Holding activity

The holding must first be eligible.

| Product | Active when |
| --- | --- |
| `CURRENT_ACCOUNT`, `SAVINGS` | Recent transaction **or** positive balance |
| `MORTGAGE`, `PERSONAL_LOAN` | Positive balance |
| `EWALLET`, `CREDIT_CARD` | Recent transaction |
| `PENSION` | Always |
| `BOND`, `STRUCTURED_PRODUCT` | Positive market value **and** maturity date on or after the assessment date |
| `EQUITY`, `UNIT_TRUST` | Positive market value |
| `LIFE_INSURANCE`, `GENERAL_INSURANCE` | Active policy **and** maturity date on or after the assessment date |

A recent transaction must be explicitly customer-initiated and within the
previous 12 calendar months, including both boundary dates. For 2025-01-31, the
window starts on 2024-01-31. Bank transactions must be `POSTED`; wallet
transactions must be `COMPLETED`. Future, failed, reversed, pending, and
bank-initiated transactions do not count.

Missing values do not satisfy rules that require them. An unknown product
subtype can be eligible but is inactive with reason `UNSUPPORTED_PRODUCT`.
Account status and insurance policy status are separate. Eligibility reasons
show the first failed rule; activity reasons show the result.

## Data products

| Model | Grain and scope |
| --- | --- |
| `int_customer_eligibility` | One row per assessed customer, including ineligible customers |
| `fct_customer_product_holdings` | One row per owner, source system, and holding, including ineligible records |
| `dim_retail_customers` | One row per eligible customer |

Join the fact and dimension on `customer_id` and `as_of_date`. `BANK` and
`EWALLET` distinguish overlapping holding IDs. Joint holdings count once per
owner, so customer-level counts do not give a unique account count. The demo
does not merge customers by real-world ID, sum money across currencies, or
infer a separate wealth segment.

## Dates and limits

`as_of_date` defaults to the warehouse's current date. The sample has one
snapshot, dated 2025-01-31. Earlier assessments have no source records; later
assessments use the last available image. The pipeline selects each record's
latest `image_date` on or before the assessment date. Product effective
intervals include the start date and exclude the end date. The marts are
rebuilt for one assessment; they do not retain history.

The pipeline assumes retained per-record history and no unmarked deletions.
Real feeds need deletion markers or validity intervals. `dbt build` tests the
rules, keys, relationships, and data consistency, but does not publish
atomically. Before production, review the rule interpretations and add access
controls, source monitoring, and historical storage.
