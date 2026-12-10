"""
Generate synthetic daily campaign performance data for the Pulse Music
Analytics source database.

This module takes the clean marketing campaigns produced by
marketing_campaigns.py and breaks each campaign's lifetime totals
(spend, impressions, clicks, conversions) down into one row per
campaign per day.

Daily rows reconcile exactly with their parent campaign:

    sum(daily spend)        == campaign spend
    sum(daily impressions)  == campaign impressions
    sum(daily clicks)       == campaign clicks
    sum(daily conversions)  == campaign conversions

and satisfy the same logical relationships at the daily level:

    daily clicks      <= daily impressions
    daily conversions <= daily clicks

Daily volume follows a pacing curve (launch ramp-up, gentle fade for
long campaigns, day-of-week effects by channel, and random noise).

Campaigns without an end_date are treated as still running and produce
rows through the end of the analytical period.

Intentional data-quality anomalies (duplicate rows, missing metrics,
clicks exceeding impressions, and so on) should be introduced
separately during the raw/staging data-quality process.
"""

import random
from datetime import date, datetime, timedelta
from decimal import Decimal

from . import config
from .marketing_campaigns import generate_marketing_campaigns
from .utils import generate_uuid, random_integer


# ---------------------------------------------------------------------------
# Generation settings
# ---------------------------------------------------------------------------

ANALYTICAL_END_DATE = date.fromisoformat(
    config.ANALYTICAL_END_DATE
)

# Number of days over which a new campaign ramps up to full volume.
RAMP_UP_DAYS = 3

# Daily noise applied to pacing weights.
DAILY_NOISE_RANGE = (0.60, 1.40)

# Additional per-day variation in click-through and conversion rates.
RATE_NOISE_RANGE = (0.80, 1.20)

# Multipliers by weekday (Monday=0 ... Sunday=6).
DEFAULT_WEEKDAY_FACTORS = [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0]

CHANNEL_WEEKDAY_FACTORS = {
    # Consumer-facing channels peak in the evenings and at weekends.
    "Social Media": [0.95, 0.95, 1.00, 1.00, 1.05, 1.10, 1.10],
    "Influencer": [0.95, 0.95, 1.00, 1.00, 1.05, 1.10, 1.10],
    "In-App": [0.95, 0.95, 1.00, 1.00, 1.05, 1.10, 1.10],
    # Business-hours channels peak midweek.
    "Email": [1.10, 1.15, 1.15, 1.10, 1.00, 0.70, 0.60],
    "Search": [1.05, 1.05, 1.05, 1.05, 1.00, 0.90, 0.90],
    "Affiliate": [1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00],
    "Display": [1.00, 1.00, 1.00, 1.00, 1.00, 0.95, 0.95],
}


# ---------------------------------------------------------------------------
# Integer allocation
# ---------------------------------------------------------------------------

def allocate_integer(
    total: int,
    weights: list[float],
    caps: list[int] | None = None,
) -> list[int]:
    """
    Split an integer total across buckets in proportion to weights.

    The result always sums to total (unless the caps make that
    impossible) and never exceeds a bucket's cap. Fractional
    remainders are given to the buckets with the largest remainder.
    Anything a capped bucket cannot take is redistributed across the
    remaining buckets.
    """
    n = len(weights)
    result = [0] * n
    remaining = total

    active = [
        i for i in range(n)
        if weights[i] > 0 and (caps is None or caps[i] > 0)
    ]

    while remaining > 0 and active:
        weight_sum = sum(weights[i] for i in active)

        shares = {
            i: remaining * weights[i] / weight_sum
            for i in active
        }
        allocation = {i: int(shares[i]) for i in active}

        leftover = remaining - sum(allocation.values())

        by_remainder = sorted(
            active,
            key=lambda i: shares[i] - allocation[i],
            reverse=True,
        )

        for i in by_remainder[:leftover]:
            allocation[i] += 1

        for i in active:
            room = (
                caps[i] - result[i]
                if caps is not None
                else allocation[i]
            )
            given = min(allocation[i], room)
            result[i] += given
            remaining -= given

        if caps is not None:
            active = [
                i for i in active if result[i] < caps[i]
            ]

    return result


# ---------------------------------------------------------------------------
# Campaign calendar and pacing
# ---------------------------------------------------------------------------

def get_campaign_days(campaign: dict) -> list[date]:
    """
    Return every day a campaign ran within the analytical period.
    """
    start = campaign["start_date"]

    end = campaign["end_date"]
    if end is None or end > ANALYTICAL_END_DATE:
        end = ANALYTICAL_END_DATE

    if end < start:
        return []

    return [
        start + timedelta(days=offset)
        for offset in range((end - start).days + 1)
    ]


def generate_pacing_weights(
    channel: str,
    days: list[date],
) -> list[float]:
    """
    Generate a relative daily volume weight for each campaign day.

    Combines a launch ramp-up, a mild fade across long campaigns,
    channel-specific weekday effects, and random noise.
    """
    weekday_factors = CHANNEL_WEEKDAY_FACTORS.get(
        channel,
        DEFAULT_WEEKDAY_FACTORS,
    )

    total_days = len(days)
    weights = []

    for index, day in enumerate(days):
        ramp = min(1.0, (index + 1) / RAMP_UP_DAYS)

        # Volume decays up to 25% across the campaign's lifetime.
        fade = 1.0 - 0.25 * (index / max(total_days - 1, 1))

        weekday = weekday_factors[day.weekday()]

        noise = random.uniform(*DAILY_NOISE_RANGE)

        weights.append(ramp * fade * weekday * noise)

    return weights


# ---------------------------------------------------------------------------
# Daily metric generation
# ---------------------------------------------------------------------------

def allocate_spend(
    total_spend: Decimal,
    weights: list[float],
) -> list[Decimal]:
    """
    Split campaign spend across days, exact to the cent.
    """
    total_cents = int(
        (total_spend * 100).to_integral_value()
    )

    cents = allocate_integer(total_cents, weights)

    return [
        (Decimal(c) / 100).quantize(Decimal("0.01"))
        for c in cents
    ]


def generate_daily_metrics(campaign: dict) -> list[dict]:
    """
    Break a campaign's totals down into daily metric values.
    """
    days = get_campaign_days(campaign)

    if not days:
        return []

    weights = generate_pacing_weights(
        campaign["channel"],
        days,
    )

    daily_spend = allocate_spend(
        campaign["spend"],
        weights,
    )

    daily_impressions = allocate_integer(
        campaign["impressions"],
        weights,
    )

    # Clicks follow impressions, with some day-to-day CTR variation.
    click_weights = [
        impressions * random.uniform(*RATE_NOISE_RANGE)
        for impressions in daily_impressions
    ]

    daily_clicks = allocate_integer(
        campaign["clicks"],
        click_weights,
        caps=daily_impressions,
    )

    # Conversions follow clicks, with some conversion-rate variation.
    conversion_weights = [
        clicks * random.uniform(*RATE_NOISE_RANGE)
        for clicks in daily_clicks
    ]

    daily_conversions = allocate_integer(
        campaign["conversions"],
        conversion_weights,
        caps=daily_clicks,
    )

    return [
        {
            "day": day,
            "spend": daily_spend[i],
            "impressions": daily_impressions[i],
            "clicks": daily_clicks[i],
            "conversions": daily_conversions[i],
        }
        for i, day in enumerate(days)
    ]


# ---------------------------------------------------------------------------
# Record generation
# ---------------------------------------------------------------------------

def generate_loaded_at(performance_date: date) -> datetime:
    """
    Generate the timestamp at which a day's performance was recorded.

    Performance is loaded in the early hours after the day ends, and
    never later than the end of the analytical period.
    """
    loaded_at = datetime.combine(
        performance_date + timedelta(days=1),
        datetime.min.time(),
    ).replace(
        hour=random_integer(1, 6),
        minute=random_integer(0, 59),
        second=random_integer(0, 59),
    )

    analytical_end = datetime.combine(
        ANALYTICAL_END_DATE,
        datetime.max.time(),
    )

    return min(loaded_at, analytical_end)


def generate_campaign_performance_rows(
    campaign: dict,
) -> list[dict]:
    """
    Generate all daily performance rows for one campaign.
    """
    rows = []

    for metrics in generate_daily_metrics(campaign):
        rows.append({
            "performance_id": generate_uuid(),
            "campaign_id": campaign["campaign_id"],
            "performance_date": metrics["day"],
            "spend": metrics["spend"],
            "impressions": metrics["impressions"],
            "clicks": metrics["clicks"],
            "conversions": metrics["conversions"],
            "created_at": generate_loaded_at(metrics["day"]),
        })

    return rows


# ---------------------------------------------------------------------------
# Public generator
# ---------------------------------------------------------------------------

def generate_campaign_performance(
    campaigns: list[dict] | None = None,
) -> list[dict]:
    """
    Generate clean daily campaign performance records.

    Pass in the campaigns returned by generate_marketing_campaigns()
    so that daily rows reconcile with the campaign table. If no
    campaigns are supplied, a fresh set is generated (note that these
    will not match any campaigns generated elsewhere).
    """
    if campaigns is None:
        campaigns = generate_marketing_campaigns()

    performance = []

    for campaign in campaigns:
        performance.extend(
            generate_campaign_performance_rows(campaign)
        )

    return performance
