# dbt Pipeline: Customer 360 Data Product

**A dbt pipeline demo for creating a banking customer data product.**

![Python 3.15+](https://img.shields.io/badge/Python-3.15%2B-3776AB?logo=python&logoColor=white)
![dbt Core](https://img.shields.io/badge/dbt-Core-FF694B?logo=dbt&logoColor=white)
![DuckDB](https://img.shields.io/badge/DuckDB-local-FFF000?logo=duckdb&logoColor=black)

This project was made to help aspiring data engineers learn how to create
a data product using dbt.

The theme of the data is retail banking customers and applying business logic
on a customer's demographic, accounts, and transaction data.

>[!Note] Note
>Banks are complex with convoluted rules and processes.
>This demo "attempts" to illustrate and codify some of these rules.

<details>
<summary>Click to expand</summary>

- [Business rules](docs/business-rules.md) defines who is a retail customer
    and who is active.
- [Rule implementation](docs/rule-implementation.md) explains how the business
    rules are applied in the dbt models.
</details>

## Problem Statement

A data warehouse may contain raw customer, account, and transaction data, but it
often lacks the business logic needed to identify specific segments and
propositions of customers. This project demonstrates how to transform raw data
into meaningful insights using dbt.

## Objective

The objective of this data product is to identify and analyze retail banking
customers based on their eligibility and activity status, providing insights
into customer segments and product holdings.

```text
.
├── config
│   └── raw                       # Table schema for raw data
├── docs
│   ├── business-rules.md         # Business rules manual
│   └── rule-implementation.md    # Implementation of business rules
├── macros                        # Custom dbt macros
├── models
│   ├── intermediate              # Intermediate models
│   ├── marts                     # Data mart models
│   ├── staging                   # Staging models
│   ├── schema.yml                # Schema definitions
│   └── unit_tests.yml            # Unit tests for models
├── seeds                         # Seed data for the project
├── src                           # Source code for the project
│   └── customer360_dbt_pipeline  # Synthetic data generator
└── target                        # Compiled dbt artifacts and database
```

## Data Products

Recommended read: [What is a data product?](https://www.ibm.com/think/topics/data-product)

Below is the flow of data through the pipeline.

```text
CSV seeds (raw data) → staging → business rules → holdings → customers
```

| Model                           | Contents                                                         |
| ------------------------------- | ---------------------------------------------------------------- |
| `int_customer_eligibility`      | All customers, with eligibility decisions and reasons.           |
| `fct_customer_product_holdings` | Each owner and holding, with eligibility and activity decisions. |
| `dim_retail_customers`          | Eligible customers, their activity status, and product counts.   |

## Getting Started

Install [uv](https://docs.astral.sh/uv/).

```bash
# Install dependencies as specified in the lock file
uv sync --locked

# Run the dbt build command to create models and run tests
uv run dbt build --profiles-dir . --vars '{as_of_date: "2025-01-31"}'
```

>[!CAUTION] Caution
>Running the following command will replace the CSV files in `seeds/`.

To generate the sample data, run:

```bash
uv run customer360-dbt-pipeline
```

The build loads the sample data, creates the models, and runs the tests. The
database will be stored in `target/customer360.duckdb`.

## Explore

Open the database with the DuckDB CLI:

```bash
duckdb target/customer360.duckdb
```

```sql
select is_active_customer, count(*) as customers
from main.dim_retail_customers
group by is_active_customer;
```

![DuckDB example](images/duckdb-example.png)

To view the dbt documentation:

```bash
# Generate the dbt docs
uv run dbt docs generate --profiles-dir . --vars '{as_of_date: "2025-01-31"}'

# Serve the dbt docs (i.e., open in a web browser)
uv run dbt docs serve --profiles-dir .
```

The sample data has one snapshot, dated 2025-01-31. Use this date for a
repeatable demo. See [rule implementation](docs/rule-implementation.md) for
date handling, test scope, and production limits.

![Lineage example](images/lineage-example.png)

## Linting and Formatting

>[!Note]
>The following command checks and fixes SQL files
>using SQLFluff with the specified configuration.

```sh
env DBT_PROFILES_DIR=. uv run sqlfluff fix --check \
  --config .sqlfluff \
  --dialect duckdb --processes 1 models
```

## License

This project is licensed under the MIT License.
See the [LICENSE](LICENSE) file for details.
