"""
Generate synthetic marketing campaign data for the Pulse Music Analytics
source database.

This module generates clean marketing campaign configuration and
performance data that conforms to the source.marketing_campaigns table
structure.

Campaigns are generated across multiple marketing channels and
business objectives. Performance metrics are generated with logical
relationships:

    clicks <= impressions
    conversions <= clicks
    spend <= budget

Channel-specific performance characteristics are used to make the
synthetic campaign data more realistic.

Intentional data-quality anomalies such as spend exceeding budget,
clicks exceeding impressions, conversions exceeding clicks, duplicate
campaigns, invalid channels, future dates, whitespace issues, and
missing performance metrics should be introduced separately during the
raw/staging data-quality process.
"""

import random
from datetime import date, datetime, timedelta
from decimal import Decimal

from . import config
from .utils import (
    generate_uuid,
    random_choice,
    random_decimal,
    random_date,
    random_integer,
    random_timestamp,
    weighted_choice,
)

# ---------------------------------------------------------------------------
# Generation settings
# ---------------------------------------------------------------------------

CAMPAIGN_START_DATE = date.fromisoformat(config.ANALYTICAL_START_DATE)

CAMPAIGN_END_DATE = date.fromisoformat(config.ANALYTICAL_END_DATE)

CAMPAIGN_OBJECTIVE_MISSING_RATE = config.MISSING_VALUE_RATES["campaign_objective"]

PERFORMANCE_METRICS_MISSING_RATE = config.MISSING_VALUE_RATES["campaign_metrics"]

ACTIVE_CAMPAIGN_RATE = 0.20


# ---------------------------------------------------------------------------
# Campaign naming
# ---------------------------------------------------------------------------

CAMPAIGN_NAME_PREFIXES = [
    "Pulse",
    "Discover",
    "Listen",
    "Stream",
    "Premium",
    "Sound",
    "Music",
    "Your Music",
    "New Music",
    "Fresh Sounds",
    "Summer",
    "Winter",
    "Holiday",
    "Weekend",
    "Daily",
    "Global",
    "Next Wave",
    "Artist Spotlight",
    "Premium Plus",
    "Unlimited",
]

CAMPAIGN_NAME_THEMES = [
    "Discovery",
    "Unlimited",
    "Premium",
    "New Releases",
    "Music Discovery",
    "Listening",
    "Engagement",
    "Summer Sounds",
    "Daily Listening",
    "Premium Upgrade",
    "Artist Discovery",
    "Playlist Discovery",
    "Fresh Tracks",
    "Better Listening",
    "Year End",
    "New Year",
    "Music Everywhere",
    "Discover More",
]


def generate_campaign_name() -> str:
    """
    Generate a plausible marketing campaign name.
    """
    prefix = random_choice(CAMPAIGN_NAME_PREFIXES)

    theme = random_choice(CAMPAIGN_NAME_THEMES)

    return f"{prefix} {theme}"


# ---------------------------------------------------------------------------
# Channel and objective generation
# ---------------------------------------------------------------------------


def generate_channel() -> str:
    """
    Generate the marketing channel.
    """
    return weighted_choice(
        {
            "Social Media": 0.25,
            "Email": 0.20,
            "Search": 0.15,
            "Display": 0.12,
            "Influencer": 0.10,
            "Affiliate": 0.08,
            "In-App": 0.10,
        }
    )


def generate_campaign_objective() -> str | None:
    """
    Generate the campaign objective.

    A small percentage of records intentionally have no objective
    because the source specification allows campaign_objective to
    be NULL.
    """
    if random.random() < CAMPAIGN_OBJECTIVE_MISSING_RATE:
        return None

    return weighted_choice(
        {
            "Acquisition": 0.30,
            "Retention": 0.20,
            "Engagement": 0.20,
            "Conversion": 0.20,
            "Brand Awareness": 0.10,
        }
    )


# ---------------------------------------------------------------------------
# Campaign dates
# ---------------------------------------------------------------------------


def generate_start_date() -> date:
    """
    Generate a campaign start date within the analytical period.
    """
    return random_date(
        CAMPAIGN_START_DATE,
        CAMPAIGN_END_DATE,
    )


def generate_end_date(
    start_date: date,
) -> date | None:
    """
    Generate a campaign end date.

    Some campaigns remain active and therefore have no end date.
    """
    if random.random() < ACTIVE_CAMPAIGN_RATE:
        return None

    max_duration = (CAMPAIGN_END_DATE - start_date).days

    if max_duration <= 0:
        return start_date

    # Campaigns generally last from several days to roughly
    # three months.
    duration = min(
        random_integer(7, 90),
        max_duration,
    )

    return start_date + timedelta(days=duration)


# ---------------------------------------------------------------------------
# Budget and spend
# ---------------------------------------------------------------------------


def generate_budget(
    channel: str,
) -> Decimal:
    """
    Generate a campaign budget based on marketing channel.

    Larger paid media channels generally receive larger budgets than
    email or affiliate campaigns.
    """
    budget_ranges = {
        "Social Media": (5_000, 100_000),
        "Email": (1_000, 25_000),
        "Search": (5_000, 75_000),
        "Display": (5_000, 80_000),
        "Influencer": (3_000, 60_000),
        "Affiliate": (2_000, 40_000),
        "In-App": (5_000, 75_000),
    }

    minimum, maximum = budget_ranges[channel]

    return random_decimal(
        minimum,
        maximum,
        decimal_places=2,
    )


def generate_spend(
    budget: Decimal,
    end_date: date | None,
) -> Decimal:
    """
    Generate actual campaign spend.

    Completed campaigns generally spend a larger proportion of their
    allocated budget. Active campaigns may have spent less so far.

    The clean generator never exceeds the campaign budget.
    """
    if end_date is None:
        spend_ratio = random.uniform(
            0.15,
            0.85,
        )
    else:
        spend_ratio = random.uniform(
            0.65,
            1.00,
        )

    spend = budget * Decimal(str(spend_ratio))

    return spend.quantize(Decimal("0.01"))


# ---------------------------------------------------------------------------
# Performance metrics
# ---------------------------------------------------------------------------

CHANNEL_CTR_RANGES = {
    "Social Media": (0.008, 0.025),
    "Email": (0.020, 0.080),
    "Search": (0.025, 0.070),
    "Display": (0.004, 0.015),
    "Influencer": (0.010, 0.035),
    "Affiliate": (0.015, 0.050),
    "In-App": (0.015, 0.050),
}


CHANNEL_CONVERSION_RANGES = {
    "Social Media": (0.015, 0.050),
    "Email": (0.030, 0.100),
    "Search": (0.040, 0.120),
    "Display": (0.010, 0.035),
    "Influencer": (0.020, 0.070),
    "Affiliate": (0.030, 0.100),
    "In-App": (0.030, 0.090),
}


def generate_impressions(
    channel: str,
    spend: Decimal,
) -> int:
    """
    Generate campaign impressions based on spend and channel.

    Different channels have different approximate media costs.
    """
    cost_per_thousand_impressions = {
        "Social Media": random.uniform(4, 12),
        "Email": random.uniform(1, 4),
        "Search": random.uniform(8, 25),
        "Display": random.uniform(3, 10),
        "Influencer": random.uniform(6, 20),
        "Affiliate": random.uniform(4, 15),
        "In-App": random.uniform(3, 12),
    }

    cpm = cost_per_thousand_impressions[channel]

    impressions = (float(spend) / cpm) * 1_000

    # Add realistic variation.
    variation = random.uniform(
        0.85,
        1.15,
    )

    impressions *= variation

    return max(
        0,
        int(impressions),
    )


def generate_clicks(
    channel: str,
    impressions: int,
) -> int:
    """
    Generate campaign clicks using a channel-specific click-through
    rate.

    Clicks are always less than or equal to impressions.
    """
    minimum_ctr, maximum_ctr = CHANNEL_CTR_RANGES[channel]

    ctr = random.uniform(
        minimum_ctr,
        maximum_ctr,
    )

    clicks = int(impressions * ctr)

    return min(
        clicks,
        impressions,
    )


def generate_conversions(
    channel: str,
    clicks: int,
) -> int:
    """
    Generate campaign conversions using a channel-specific
    conversion rate.

    Conversions are always less than or equal to clicks.
    """
    minimum_rate, maximum_rate = CHANNEL_CONVERSION_RANGES[channel]

    conversion_rate = random.uniform(
        minimum_rate,
        maximum_rate,
    )

    conversions = int(clicks * conversion_rate)

    return min(
        conversions,
        clicks,
    )


# ---------------------------------------------------------------------------
# Campaign generation
# ---------------------------------------------------------------------------


def generate_campaign() -> dict:
    """
    Generate one clean marketing campaign.
    """
    channel = generate_channel()

    objective = generate_campaign_objective()

    start_date = generate_start_date()

    end_date = generate_end_date(start_date)

    budget = generate_budget(channel)

    spend = generate_spend(
        budget,
        end_date,
    )

    # Performance metrics are generated independently from the
    # campaign objective but remain logically consistent.
    impressions = generate_impressions(
        channel,
        spend,
    )

    clicks = generate_clicks(
        channel,
        impressions,
    )

    conversions = generate_conversions(
        channel,
        clicks,
    )

    created_at = datetime.combine(
        start_date,
        datetime.min.time(),
    )

    # Campaign records can be created slightly before the campaign
    # begins, representing campaign setup/configuration.
    if start_date > CAMPAIGN_START_DATE:
        creation_days_before = random_integer(
            0,
            min(
                30,
                (start_date - CAMPAIGN_START_DATE).days,
            ),
        )

        created_at -= timedelta(
            days=creation_days_before,
        )

    created_at = created_at.replace(
        hour=random_integer(0, 23),
        minute=random_integer(0, 59),
        second=random_integer(0, 59),
    )

    analytical_end = datetime.combine(
        CAMPAIGN_END_DATE,
        datetime.max.time(),
    )

    updated_at = random_timestamp(
        created_at,
        analytical_end,
    )

    return {
        "campaign_id": generate_uuid(),
        "campaign_name": generate_campaign_name(),
        "channel": channel,
        "campaign_objective": objective,
        "start_date": start_date,
        "end_date": end_date,
        "budget": budget,
        "spend": spend,
        "impressions": impressions,
        "clicks": clicks,
        "conversions": conversions,
        "created_at": created_at,
        "updated_at": updated_at,
    }


# ---------------------------------------------------------------------------
# Public generator
# ---------------------------------------------------------------------------


def generate_marketing_campaigns(
    count: int | None = None,
) -> list[dict]:
    """
    Generate clean marketing campaign records.

    The generated records satisfy the primary logical relationships
    expected by the source database:

        spend <= budget
        clicks <= impressions
        conversions <= clicks
        end_date >= start_date

    Deliberate data-quality anomalies are introduced separately during
    raw/staging processing.
    """
    if count is None:
        count = config.FIXED_ROW_COUNTS["marketing_campaigns"]

    if count < 0:
        raise ValueError("count cannot be negative")

    campaigns = []

    for _ in range(count):
        campaigns.append(generate_campaign())

    return campaigns
