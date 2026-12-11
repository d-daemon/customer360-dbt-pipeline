# Retail Banking Business Rule Manual

You can imagine a bank has a manual containing the rules and criteria for
customer and product eligibility, as well as definitions for active holdings
and other business rules. This allows consistent reporting and decision-making
across the organization.

## Customer definition

1. Customer must have a `real_id` to be considered a customer.
2. Customer must be at least 18 years old.
3. Customer must not be deceased.
4. Customer must have `RETAIL` bank sector.
5. Customer must have `INDIVIDUAL` or `SHELL_COMPANY` customer type.
6. Customer must not have exited the bank relationship.

## Product-holding definition

1. Product code must be active.
2. Product must allow joint ownership if held jointly by customers.
3. Account status must be active, inactive, or dormant.

## Active product-holding definition

1. Product-holding must meet all criteria defined in the "Product-holding definition" section.
2. Product-domain specific criterias must be met:
   1. Current and Savings:
      1. Customer-initiated transaction in the past 12-months
      OR Account must have a positive balance.
   2. Loans (mortgage, personal instalment):
      1. Account balance must be positive.
   3. E-wallet:
      1. Customer-initiated transaction in the past 12-months.
   4. Credit card:
      1. Customer-initiated transaction in the past 12-months.
   5. Pension:
      1. All pension accounts are considered active.
   6. Investment:
      1. Bonds
         1. Maturity date must be greater or equal to the current date.
         2. Market value must be positive.
      2. Equity
         1. Market value must be positive.
      3. Unit Trusts (Mutual funds)
         1. Market value must be positive.
      4. Structured products
         1. Maturity date must be greater or equal to the current date.
         2. Market value must be positive.
   7. Insurance:
      1. Life insurance
         1. Policy must be active.
         2. Maturity date must not have passed.
      2. General insurance
         1. Policy must be active.
         2. Maturity date must not have passed.
