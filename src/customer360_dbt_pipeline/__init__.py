"""Generate deterministic, entirely fictional source extracts for the demo."""

import csv
import random
from datetime import date, timedelta
from pathlib import Path

SNAPSHOT = date(2025, 1, 31)
SEED_DIRECTORY = Path(__file__).resolve().parents[2] / "seeds"

PRODUCTS = [
    (101, "Everyday current", "DEPOSIT", "CURRENT_ACCOUNT", True, True),
    (102, "Rainy day savings", "DEPOSIT", "SAVINGS", True, True),
    (103, "Home mortgage", "LENDING", "MORTGAGE", True, True),
    (104, "Personal instalment loan", "LENDING", "PERSONAL_LOAN", False, True),
    (105, "Pocket wallet", "EWALLET", "EWALLET", False, True),
    (106, "Explorer credit card", "CARD", "CREDIT_CARD", False, True),
    (107, "Future pension", "PENSION", "PENSION", False, True),
    (108, "Government bond", "INVESTMENT", "BOND", True, True),
    (109, "Global equity", "INVESTMENT", "EQUITY", True, True),
    (110, "World unit trust", "INVESTMENT", "UNIT_TRUST", True, True),
    (111, "Structured note", "INVESTMENT", "STRUCTURED_PRODUCT", True, True),
    (112, "Life cover", "INSURANCE", "LIFE_INSURANCE", True, True),
    (113, "Home cover", "INSURANCE", "GENERAL_INSURANCE", True, True),
    (114, "Legacy current", "DEPOSIT", "CURRENT_ACCOUNT", True, False),
    (115, "Term deposit (not specified)", "DEPOSIT", "TIME_DEPOSIT", True, True),
]


def write_rows(name: str, rows: list[dict[str, object]]) -> None:
    path = SEED_DIRECTORY / f"{name}.csv"
    with path.open("w", newline="", encoding="utf-8") as file:
        writer = csv.DictWriter(file, fieldnames=list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)


def main() -> None:
    rng = random.Random(360)
    SEED_DIRECTORY.mkdir(parents=True, exist_ok=True)
    first_names = [
        "Alex",
        "Avery",
        "Blair",
        "Charlie",
        "Drew",
        "Jamie",
        "Jordan",
        "Morgan",
        "Riley",
        "Taylor",
    ]
    last_names = [
        "Chan",
        "Chen",
        "Garcia",
        "Khan",
        "Lee",
        "Martin",
        "Patel",
        "Singh",
        "Tan",
        "Wong",
    ]

    products = [
        {
            "product_code": code,
            "product_name": name,
            "product_family": family,
            "product_sub_type": subtype,
            "joint_allowed_indicator": joint,
            "active_indicator": active,
            "effective_from_date": "2010-01-01",
            "effective_to_date": None,
        }
        for code, name, family, subtype, joint, active in PRODUCTS
    ]
    customers = []
    accounts = []
    ownerships = []
    transactions = []
    wallet_customers = []
    wallets = []
    wallet_transactions = []

    for customer_id in range(1, 161):
        birth = date(1945, 1, 1) + timedelta(days=rng.randrange(20000))
        if customer_id == 1:
            birth = date(2007, 1, 31)
        elif customer_id == 2:
            birth = date(2007, 2, 1)
        customers.append(
            {
                "image_date": SNAPSHOT,
                "customer_id": customer_id,
                "real_id": None if customer_id % 23 == 0 else f"SYN-{customer_id:05d}",
                "first_name": rng.choice(first_names),
                "last_name": rng.choice(last_names),
                "customer_type": "CORPORATE"
                if customer_id % 29 == 0
                else ("SHELL_COMPANY" if customer_id % 17 == 0 else "INDIVIDUAL"),
                "bank_sector": "COMMERCIAL" if customer_id % 31 == 0 else "RETAIL",
                "customer_join_date": "2015-01-01",
                "customer_exit_date": "2024-12-01" if customer_id % 37 == 0 else None,
                "date_of_birth": birth,
                "deceased_indicator": customer_id % 41 == 0,
                "country_of_residence": rng.choice(["HK", "SG", "GB"]),
            }
        )

        # Leave some customers without holdings, so inactivity is visible.
        if customer_id % 19 == 0:
            continue
        for offset in range(1 + (customer_id % 3 == 0)):
            account_number = customer_id * 10 + offset
            code, _, _, subtype, _, _ = PRODUCTS[(customer_id + offset) % len(PRODUCTS)]
            if subtype == "EWALLET":
                code = 101
            joint = customer_id % 11 == 0
            accounts.append(
                {
                    "image_date": SNAPSHOT,
                    "customer_id": customer_id,
                    "account_number": account_number,
                    "product_code": code,
                    "account_status": "CLOSED"
                    if customer_id % 13 == 0
                    else ("DORMANT" if customer_id % 7 == 0 else "ACTIVE"),
                    "account_open_date": "2020-01-01",
                    "account_close_date": None,
                    "joint_account_indicator": joint,
                    "primary_customer_id": customer_id,
                    "balance": rng.choice([0, 0, 1200, 8500]),
                    "currency_code": rng.choice(["HKD", "USD"]),
                    "market_value": rng.choice([0, 0, 5000, 12500]),
                    "maturity_date": rng.choice(
                        ["2024-12-31", "2025-01-31", "2027-12-31"]
                    ),
                    "policy_status": "ACTIVE" if customer_id % 4 else "LAPSED",
                }
            )
            ownerships.append(
                {
                    "image_date": SNAPSHOT,
                    "customer_id": customer_id,
                    "account_number": account_number,
                    "account_open_date": "2020-01-01",
                    "account_close_date": None,
                    "ownership_role": "PRIMARY_OWNER",
                    "primary_owner_indicator": True,
                }
            )
            if joint:
                joint_owner = customer_id % 160 + 1
                ownerships.append(
                    {
                        "image_date": SNAPSHOT,
                        "customer_id": joint_owner,
                        "account_number": account_number,
                        "account_open_date": "2020-01-01",
                        "account_close_date": None,
                        "ownership_role": "JOINT_OWNER",
                        "primary_owner_indicator": False,
                    }
                )
            tx_date = rng.choice(
                ["2024-01-30", "2024-01-31", "2024-11-15", "2025-02-01"]
            )
            transactions.append(
                {
                    "image_date": SNAPSHOT,
                    "transaction_id": f"TX-{account_number}",
                    "account_number": account_number,
                    "customer_id": customer_id,
                    "transaction_timestamp": f"{tx_date} 12:00:00",
                    "transaction_type": "TRANSFER" if customer_id % 4 else "FEE",
                    "transaction_status": "POSTED"
                    if account_number % 7
                    else "REVERSED",
                    "customer_initiated_indicator": customer_id % 4 != 0,
                }
            )

        if customer_id % 4 == 0:
            wallet_customer_id = 10000 + customer_id
            wallet_id = 20000 + customer_id
            wallet_customers.append(
                {
                    "image_date": SNAPSHOT,
                    "wallet_customer_id": wallet_customer_id,
                    "customer_id": customer_id,
                    "kyc_status": "VERIFIED",
                }
            )
            wallets.append(
                {
                    "image_date": SNAPSHOT,
                    "wallet_account_id": wallet_id,
                    "wallet_customer_id": wallet_customer_id,
                    "product_code": 105,
                    "account_status": "ACTIVE" if customer_id % 12 else "DORMANT",
                    "ledger_balance": rng.choice([0, 100, 1000]),
                    "currency_code": "HKD",
                }
            )
            wallet_transactions.append(
                {
                    "image_date": SNAPSHOT,
                    "wallet_transaction_id": f"WTX-{wallet_id}",
                    "wallet_account_id": wallet_id,
                    "transaction_timestamp": f"{rng.choice(['2024-01-30', '2024-01-31', '2024-12-01', '2025-02-01'])} 10:00:00",
                    "transaction_type": "MERCHANT_QR",
                    "transaction_status": "COMPLETED" if customer_id % 8 else "FAILED",
                    "customer_initiated_indicator": customer_id % 16 != 0,
                }
            )

    for name, rows in (
        ("ref_product", products),
        ("raw_customer", customers),
        ("raw_account", accounts),
        ("raw_account_ownership", ownerships),
        ("raw_transaction", transactions),
        ("raw_ewallet_customer", wallet_customers),
        ("raw_ewallet_account", wallets),
        ("raw_ewallet_transaction", wallet_transactions),
    ):
        write_rows(name, rows)
        print(f"Wrote {len(rows):3} rows to seeds/{name}.csv")


if __name__ == "__main__":
    main()
