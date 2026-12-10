"""
Generate historical exchange-rate data for Pulse Music Analytics.

Source:
    data/source/raw/payments.csv

Output:
    data/source/raw/exchange_rates.csv

Exchange-rate convention:
    1 unit of foreign currency = X USD.
"""

import csv
import requests

from pathlib import Path
from datetime import datetime, timezone
from decimal import Decimal

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------

PROJECT_ROOT = Path(__file__).resolve().parents[3]

PAYMENTS_FILE = PROJECT_ROOT / "data" / "source" / "raw" / "payments.csv"

API_URL = "https://api.frankfurter.dev/v2/rates"

BASE_CURRENCY = "USD"
REQUEST_TIMEOUT = 60


# ---------------------------------------------------------------------------
# Helper functions
# ---------------------------------------------------------------------------


def parse_timestamp(timestamp: str) -> datetime:
    """
    Parse a payment timestamp and normalize it to UTC.

    Naive timestamps are interpreted as UTC.
    """

    parsed = datetime.fromisoformat(timestamp.strip().replace("Z", "+00:00"))

    if parsed.tzinfo is None:
        parsed = parsed.replace(tzinfo=timezone.utc)

    return parsed.astimezone(timezone.utc)


def load_payment_metadata() -> tuple[set[str], set]:
    """
    Read payments.csv and identify the currencies and
    distinct UTC payment dates.
    """

    currencies = set()
    payment_dates = set()

    if not PAYMENTS_FILE.exists():
        raise FileNotFoundError(f"Payment file not found: {PAYMENTS_FILE}")

    with open(PAYMENTS_FILE, "r", newline="", encoding="utf-8-sig") as file:

        reader = csv.DictReader(file)

        required_columns = {"payment_timestamp", "currency"}

        if not required_columns.issubset(reader.fieldnames or []):
            raise ValueError(f"payments.csv must contain: {required_columns}")

        for row in reader:

            currency = row["currency"].strip().upper()

            timestamp = parse_timestamp(row["payment_timestamp"])

            if not currency:
                raise ValueError("Encountered an empty currency value.")

            currencies.add(currency)
            payment_dates.add(timestamp.date())

    if not currencies or not payment_dates:
        raise ValueError("No valid payment records were found.")

    return currencies, payment_dates


# ---------------------------------------------------------------------------
# Frankfurter API
# ---------------------------------------------------------------------------


def retrieve_exchange_rates(start_date, end_date, currencies: set[str]) -> list[dict]:
    """
    Retrieve historical exchange rates from Frankfurter.

    Frankfurter returns foreign currency units per USD.
    Rates are inverted to obtain USD per foreign currency.
    """

    foreign_currencies = sorted(currencies - {BASE_CURRENCY})

    if not foreign_currencies:
        return []

    params = {
        "from": start_date.isoformat(),
        "to": end_date.isoformat(),
        "base": BASE_CURRENCY,
        "quotes": ",".join(foreign_currencies),
    }

    print("Requesting historical exchange rates...")
    print(f"Date range: {start_date} to {end_date}")
    print(f"Currencies: {', '.join(foreign_currencies)}")

    response = requests.get(API_URL, params=params, timeout=REQUEST_TIMEOUT)

    response.raise_for_status()

    api_data = response.json()

    exchange_rates = []

    for record in api_data:

        api_rate = Decimal(str(record["rate"]))

        if api_rate <= 0:
            raise ValueError(f"Invalid exchange rate: {record}")

        usd_rate = Decimal("1") / api_rate

        exchange_rates.append(
            {
                "rate_date": record["date"],
                "currency": record["quote"],
                "exchange_rate_to_usd": str(usd_rate),
            }
        )

    return exchange_rates


# ---------------------------------------------------------------------------
# USD identity rates
# ---------------------------------------------------------------------------


def generate_usd_rates(payment_dates: set) -> list[dict]:
    """
    Generate USD identity rates for distinct payment dates.
    """

    return [
        {
            "rate_date": payment_date.isoformat(),
            "currency": "USD",
            "exchange_rate_to_usd": "1.000000",
        }
        for payment_date in payment_dates
    ]


# ---------------------------------------------------------------------------
# Main generator
# ---------------------------------------------------------------------------


def generate_exchange_rates() -> list[dict]:
    """
    Generate historical exchange-rate records.

    Returns
    -------
    list[dict]
        Exchange-rate records ready to be written to CSV
        by the orchestration module.
    """

    currencies, payment_dates = load_payment_metadata()

    start_date = min(payment_dates)
    end_date = max(payment_dates)

    print(f"Payment date range: {start_date} to {end_date}")
    print(f"Currencies detected: {len(currencies)}")
    print(f"Distinct payment dates: {len(payment_dates)}")

    exchange_rates = retrieve_exchange_rates(
        start_date=start_date, end_date=end_date, currencies=currencies
    )

    exchange_rates.extend(generate_usd_rates(payment_dates))

    exchange_rates.sort(key=lambda row: (row["rate_date"], row["currency"]))

    if not exchange_rates:
        raise ValueError("No exchange-rate records were generated.")

    return exchange_rates
