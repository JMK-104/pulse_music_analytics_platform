"""
Generate synthetic payment data for the Pulse Music Analytics
source database.

This module generates clean payment transaction data that conforms
to the source.payments table structure and maintains valid
relationships with the users and user_subscriptions tables.

Payments are generated based on subscription plan and billing cycle.
Monthly subscriptions generate approximately monthly payment events,
while annual subscriptions generate approximately annual payment events.

Payment user_id values always match the user associated with the
referenced subscription.

Intentional data-quality anomalies such as invalid currencies,
duplicate payments, future timestamps, payments before subscription
start dates, mismatched user identifiers, and inconsistent status
values should be introduced separately during the raw/staging
data-quality process.
"""

import random
from datetime import date, datetime, timedelta
from decimal import Decimal

from .config import (
    ANALYTICAL_END_DATE,
    CURRENCIES,
    PAYMENT_METHODS,
    PAYMENT_STATUSES,
    FIXED_ROW_COUNTS,
)
from .utils import (
    generate_uuid,
    random_decimal,
    weighted_choice,
)

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------

# TARGET_PAYMENTS = ROW_COUNTS["payments"]

ANALYTICAL_END_DATE_VALUE = date.fromisoformat(ANALYTICAL_END_DATE)


# Payment status distribution.
#
# Most payment attempts succeed. Failed, refunded, and pending
# transactions are intentionally kept relatively uncommon.
PAYMENT_STATUS_WEIGHTS = {
    "Completed": 0.94,
    "Failed": 0.04,
    "Refunded": 0.015,
    "Pending": 0.005,
}


# Probability that payment_method is missing.
PAYMENT_METHOD_MISSING_RATE = 0.03


# ---------------------------------------------------------------------------
# Subscription pricing
# ---------------------------------------------------------------------------

MONTHLY_PRICES = {
    "Premium": Decimal("9.99"),
    "Family": Decimal("14.99"),
    "Student": Decimal("4.99"),
}


ANNUAL_PRICES = {
    "Premium": Decimal("99.99"),
    "Family": Decimal("149.99"),
    "Student": Decimal("49.99"),
}


# ---------------------------------------------------------------------------
# Currency mapping
# ---------------------------------------------------------------------------

# Primary currency by user country.

COUNTRY_CURRENCY_MAP = {
    "United States": "USD",
    "United Kingdom": "GBP",
    "Canada": "CAD",
    "Australia": "AUD",
    "Germany": "EUR",
    "France": "EUR",
    "Brazil": "USD",
    "Mexico": "USD",
    "Spain": "EUR",
    "Italy": "EUR",
    "Netherlands": "EUR",
    "Sweden": "EUR",
    "Norway": "EUR",
    "South Africa": "ZAR",
    "Nigeria": "NGN",
    "Kenya": "KES",
    "Uganda": "UGX",
    "Ghana": "GHS",
    "India": "USD",
    "Japan": "USD",
}


PRIMARY_CURRENCY_RATE = 0.90


# ---------------------------------------------------------------------------
# Payment helpers
# ---------------------------------------------------------------------------


def choose_currency(user_country: str | None) -> str:
    """
    Choose a payment currency based on the user's country.

    Most transactions use the country's primary currency.
    A small proportion intentionally use another supported currency
    to simulate international billing behavior.
    """
    primary_currency = COUNTRY_CURRENCY_MAP.get(
        user_country,
        "USD",
    )

    if random.random() < PRIMARY_CURRENCY_RATE:
        return primary_currency

    alternative_currencies = [
        currency for currency in CURRENCIES if currency != primary_currency
    ]

    return random.choice(alternative_currencies)


def choose_payment_method() -> str | None:
    """
    Choose a payment method.

    A small percentage of payment records intentionally have a
    missing payment method.
    """
    if random.random() < PAYMENT_METHOD_MISSING_RATE:
        return None

    return random.choice(PAYMENT_METHODS)


def choose_payment_status() -> str:
    """Choose the status of a payment transaction."""
    return weighted_choice(PAYMENT_STATUS_WEIGHTS)


def get_base_price(
    plan_name: str,
    billing_cycle: str,
) -> Decimal:
    """
    Return the base subscription price for a paid plan.
    """
    if plan_name == "Free":
        return Decimal("0.00")

    if billing_cycle == "Monthly":
        prices = MONTHLY_PRICES

    elif billing_cycle == "Annual":
        prices = ANNUAL_PRICES

    else:
        raise ValueError(f"Unknown billing cycle: {billing_cycle}")

    if plan_name not in prices:
        raise ValueError(f"Unknown paid subscription plan: {plan_name}")

    return prices[plan_name]


def generate_payment_amount(
    plan_name: str,
    billing_cycle: str,
) -> Decimal:
    """
    Generate a realistic payment amount.

    The base plan price receives a small random variation to simulate
    taxes, promotions, regional adjustments, or minor billing differences.
    """
    base_price = get_base_price(
        plan_name=plan_name,
        billing_cycle=billing_cycle,
    )

    if base_price == Decimal("0.00"):
        return base_price

    variation = Decimal(str(round(random.uniform(-0.50, 0.50), 2)))

    amount = base_price + variation

    return max(
        Decimal("0.00"),
        amount,
    ).quantize(Decimal("0.01"))


# ---------------------------------------------------------------------------
# Payment timestamp helpers
# ---------------------------------------------------------------------------


def generate_payment_timestamp(
    billing_date: date,
) -> datetime:
    """
    Convert a billing date into a timestamp with a realistic
    time-of-day.
    """
    hour = random.randint(0, 23)
    minute = random.randint(0, 59)
    second = random.randint(0, 59)

    return datetime(
        billing_date.year,
        billing_date.month,
        billing_date.day,
        hour,
        minute,
        second,
    )


def generate_billing_dates(
    start_date: date,
    end_date: date | None,
    billing_cycle: str,
) -> list[date]:
    """
    Generate billing dates throughout a paid subscription period.

    Monthly subscriptions produce approximately one payment per month.
    Annual subscriptions produce approximately one payment per year.

    Billing dates never extend beyond the analytical observation period.
    """
    if billing_cycle not in {"Monthly", "Annual"}:
        raise ValueError(f"Unknown billing cycle: {billing_cycle}")

    effective_end_date = end_date if end_date is not None else ANALYTICAL_END_DATE_VALUE

    billing_dates = []
    current_date = start_date

    while current_date <= effective_end_date:
        billing_dates.append(current_date)

        if billing_cycle == "Monthly":
            current_date = current_date + timedelta(days=30)

        else:
            current_date = current_date + timedelta(days=365)

    return billing_dates


# ---------------------------------------------------------------------------
# Payment record generation
# ---------------------------------------------------------------------------


def generate_payment_record(
    subscription: dict,
    billing_date: date,
    user_country: str | None,
) -> dict:
    """
    Generate one payment record for one subscription billing event.
    """
    plan_name = subscription["plan_name"]
    billing_cycle = subscription["billing_cycle"]
    user_id = subscription["user_id"]

    payment_timestamp = generate_payment_timestamp(billing_date)

    amount = generate_payment_amount(
        plan_name=plan_name,
        billing_cycle=billing_cycle,
    )

    currency = choose_currency(
        user_country=user_country,
    )

    payment_method = choose_payment_method()
    payment_status = choose_payment_status()

    return {
        "payment_id": generate_uuid(),
        "payment_timestamp": payment_timestamp,
        "amount": amount,
        "currency": currency,
        "payment_method": payment_method,
        "subscription_id": subscription["subscription_id"],
        "user_id": user_id,
        "payment_status": payment_status,
        "created_at": payment_timestamp,
    }


# ---------------------------------------------------------------------------
# Subscription payment generation
# ---------------------------------------------------------------------------


def generate_subscription_payments(
    subscription: dict,
    user_country: str | None,
) -> list[dict]:
    """
    Generate all payment transactions belonging to one subscription.

    Free subscriptions do not generate payments.
    """
    if subscription["plan_name"] == "Free":
        return []

    billing_dates = generate_billing_dates(
        start_date=subscription["start_date"],
        end_date=subscription["end_date"],
        billing_cycle=subscription["billing_cycle"],
    )

    payments = []

    for billing_date in billing_dates:

        payment = generate_payment_record(
            subscription=subscription,
            billing_date=billing_date,
            user_country=user_country,
        )

        payments.append(payment)

    return payments


# ---------------------------------------------------------------------------
# Payment validation
# ---------------------------------------------------------------------------


def validate_payment(
    payment: dict,
    subscription_lookup: dict,
    user_lookup: dict,
) -> None:
    """
    Validate one payment against its parent subscription and user.

    Ensures:
    - subscription exists
    - user exists
    - payment belongs to the subscription owner
    - payment occurs within the subscription period
    - payment amount is non-negative
    """
    subscription_id = payment["subscription_id"]
    user_id = payment["user_id"]

    if subscription_id not in subscription_lookup:
        raise ValueError(f"Unknown subscription_id: {subscription_id}")

    if user_id not in user_lookup:
        raise ValueError(f"Unknown user_id: {user_id}")

    subscription = subscription_lookup[subscription_id]

    if subscription["user_id"] != user_id:
        raise ValueError("Payment user_id does not match subscription user_id")

    payment_date = payment["payment_timestamp"].date()

    subscription_start = subscription["start_date"]
    subscription_end = subscription["end_date"]

    if payment_date < subscription_start:
        raise ValueError("Payment occurs before subscription start_date")

    if subscription_end is not None and payment_date > subscription_end:
        raise ValueError("Payment occurs after subscription end_date")

    if payment["amount"] < Decimal("0.00"):
        raise ValueError("Payment amount cannot be negative")


# ---------------------------------------------------------------------------
# Public generator
# ---------------------------------------------------------------------------


def generate(
    subscriptions: list[dict],
    users: list[dict],
) -> list[dict]:
    """
    Generate payment transactions for all paid subscriptions.

    Payments are generated from subscription billing schedules rather
    than independently, ensuring referential and temporal consistency.
    """
    if not subscriptions:
        raise ValueError("subscriptions cannot be empty")

    if not users:
        raise ValueError("users cannot be empty")

    user_lookup = {user["user_id"]: user for user in users}

    subscription_lookup = {
        subscription["subscription_id"]: subscription for subscription in subscriptions
    }

    payments = []

    for subscription in subscriptions:

        user_id = subscription["user_id"]

        if user_id not in user_lookup:
            raise ValueError(f"Subscription references unknown user: {user_id}")

        user_country = user_lookup[user_id].get("country")

        subscription_payments = generate_subscription_payments(
            subscription=subscription,
            user_country=user_country,
        )

        for payment in subscription_payments:

            validate_payment(
                payment=payment,
                subscription_lookup=subscription_lookup,
                user_lookup=user_lookup,
            )

            payments.append(payment)

    # The configured target is a quality check rather than a reason
    # to fabricate payment transactions.
    #
    # If the generated count differs substantially from the target,
    # the subscription-duration model should be adjusted rather than
    # creating artificial payments.
    if len(payments) == 0:
        raise RuntimeError("No payment records were generated.")

    return payments


# ---------------------------------------------------------------------------
# Payment currency localization
# ---------------------------------------------------------------------------


def localize_payment_amounts(
    payments: list[dict],
    exchange_rates: list[dict],
) -> list[dict]:
    """
    Convert generated USD-reference payment amounts into their
    transaction currencies using historical exchange rates.

    The exchange rate represents USD per one unit of foreign currency.

    Therefore:
        local_amount = usd_amount / exchange_rate_to_usd

    The most recent exchange rate on or before the payment date
    is used.
    """

    if not payments:
        raise ValueError("payments cannot be empty")

    if not exchange_rates:
        raise ValueError("exchange_rates cannot be empty")

    # Organize exchange rates by currency.
    rates_by_currency = {}

    for rate in exchange_rates:
        currency = rate["currency"]

        rate_date = rate["rate_date"]
        if isinstance(rate_date, str):
            rate_date = date.fromisoformat(rate_date)

        exchange_rate = Decimal(str(rate["exchange_rate_to_usd"]))

        if exchange_rate <= Decimal("0"):
            raise ValueError(
                f"Invalid exchange rate for {currency}: " f"{exchange_rate}"
            )

        rates_by_currency.setdefault(currency, []).append((rate_date, exchange_rate))

    # Sort each currency's rates chronologically.
    for currency in rates_by_currency:
        rates_by_currency[currency].sort(key=lambda item: item[0])

    for payment in payments:
        currency = payment["currency"]

        # USD is the reference currency.
        if currency == "USD":
            payment["amount"] = Decimal(str(payment["amount"])).quantize(
                Decimal("0.01")
            )

            continue

        payment_date = payment["payment_timestamp"].date()

        currency_rates = rates_by_currency.get(currency)

        if not currency_rates:
            raise ValueError(f"No exchange rates found for currency: {currency}")

        # Find the latest available rate on or before
        # the payment date.
        applicable_rate = None

        for rate_date, exchange_rate in currency_rates:
            if rate_date <= payment_date:
                applicable_rate = exchange_rate
            else:
                break

        if applicable_rate is None:
            raise ValueError(
                f"No historical exchange rate available for "
                f"{currency} on or before {payment_date}"
            )

        usd_amount = Decimal(str(payment["amount"]))

        local_amount = (usd_amount / applicable_rate).quantize(Decimal("0.01"))

        payment["amount"] = local_amount

    return payments
