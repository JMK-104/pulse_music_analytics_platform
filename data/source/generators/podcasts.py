"""
Generate synthetic podcast data for the Pulse Music Analytics source database.

This module generates clean podcast master data that conforms to the
source.podcasts table structure.

Intentional data-quality anomalies such as invalid categories,
inconsistent capitalization, whitespace issues, and duplicate records
should be introduced separately during the raw/staging data-quality
process.
"""

import random
from datetime import datetime, timedelta

from . import config
from .utils import (
    generate_uuid,
    random_choice,
    random_nullable_choice,
    random_timestamp,
)


# ---------------------------------------------------------------------------
# Podcast-specific configuration
# ---------------------------------------------------------------------------

CATEGORY_MISSING_RATE = config.MISSING_VALUE_RATES[
    "podcast_category"
]

LANGUAGE_MISSING_RATE = 0.02
COUNTRY_MISSING_RATE = config.MISSING_VALUE_RATES[
    "podcast_country"
]

# Podcast-specific active rate.
ACTIVE_RATE = config.ACTIVE_RATES["podcasts"]


# ---------------------------------------------------------------------------
# Synthetic podcast name components
# ---------------------------------------------------------------------------

PODCAST_TITLE_PREFIXES = [
    "The",
    "Beyond",
    "Inside",
    "The Daily",
    "Stories From",
    "The Art of",
    "Life",
    "Modern",
    "The World of",
    "Behind",
    "Conversations",
    "Exploring",
    "Understanding",
    "The Future of",
    "Around",
    "Across",
    "Notes on",
    "The Science of",
    "Voices of",
    "The History of",
]

PODCAST_TITLE_THEMES = [
    "Technology",
    "Business",
    "Culture",
    "Society",
    "Music",
    "Science",
    "Ideas",
    "Success",
    "History",
    "Creativity",
    "Leadership",
    "Innovation",
    "Adventure",
    "Health",
    "Politics",
    "Stories",
    "Travel",
    "Media",
    "The Unknown",
    "Tomorrow",
]

PUBLISHER_PREFIXES = [
    "Pulse",
    "Northstar",
    "Summit",
    "Horizon",
    "Vertex",
    "Bluebird",
    "Silverline",
    "Redwood",
    "Brightside",
    "Evergreen",
    "Atlas",
    "Open Door",
    "Signal",
    "Frontier",
    "Echo",
    "Lighthouse",
    "Cedar",
    "Golden",
    "Independent",
    "Studio",
]

PUBLISHER_SUFFIXES = [
    "Media",
    "Studios",
    "Productions",
    "Network",
    "Audio",
    "Entertainment",
    "Collective",
    "Broadcasting",
    "Publishing",
    "Works",
]


# ---------------------------------------------------------------------------
# Podcast title generation
# ---------------------------------------------------------------------------

def generate_podcast_title() -> str:
    """
    Generate a synthetic podcast title.

    Returns:
        A synthetic podcast title.
    """

    prefix = random_choice(PODCAST_TITLE_PREFIXES)
    theme = random_choice(PODCAST_TITLE_THEMES)

    return f"{prefix} {theme}"


# ---------------------------------------------------------------------------
# Publisher generation
# ---------------------------------------------------------------------------

def generate_publisher_name() -> str:
    """
    Generate a synthetic podcast publisher name.

    Returns:
        A synthetic publisher name.
    """

    prefix = random_choice(PUBLISHER_PREFIXES)
    suffix = random_choice(PUBLISHER_SUFFIXES)

    return f"{prefix} {suffix}"


# ---------------------------------------------------------------------------
# Category generation
# ---------------------------------------------------------------------------

def generate_category() -> str | None:
    """
    Generate a podcast category.

    A small proportion of records intentionally have no category to
    represent naturally missing source data.

    Returns:
        A podcast category or None.
    """

    return random_nullable_choice(
        config.PODCAST_CATEGORIES,
        CATEGORY_MISSING_RATE,
    )


# ---------------------------------------------------------------------------
# Language generation
# ---------------------------------------------------------------------------

def generate_language() -> str | None:
    """
    Generate the primary podcast language.

    Returns:
        A language or None.
    """

    return random_nullable_choice(
        config.LANGUAGES,
        LANGUAGE_MISSING_RATE,
    )


# ---------------------------------------------------------------------------
# Country generation
# ---------------------------------------------------------------------------

def generate_country() -> str | None:
    """
    Generate the country associated with the podcast or publisher.

    Returns:
        A country or None.
    """

    return random_nullable_choice(
        config.COUNTRIES,
        COUNTRY_MISSING_RATE,
    )


# ---------------------------------------------------------------------------
# Active status generation
# ---------------------------------------------------------------------------

def generate_is_active() -> bool:
    """
    Generate the active status of a podcast.

    Returns:
        True if the podcast is active, otherwise False.
    """

    return random.random() < ACTIVE_RATE


# ---------------------------------------------------------------------------
# Timestamp generation
# ---------------------------------------------------------------------------

def generate_created_at() -> datetime:
    """
    Generate a podcast creation timestamp.

    Podcast records can exist from the platform launch through the end
    of the analytical period.

    Returns:
        A UTC-naive datetime suitable for the source TIMESTAMPTZ column.
    """

    platform_start = datetime.fromisoformat(
        config.PLATFORM_LAUNCH_DATE
    )

    analytical_end = (
        datetime.fromisoformat(config.ANALYTICAL_END_DATE)
        + timedelta(days=1)
        - timedelta(seconds=1)
    )

    return random_timestamp(
        platform_start,
        analytical_end,
    )


def generate_updated_at(created_at: datetime) -> datetime:
    """
    Generate an updated timestamp that is not earlier than created_at.

    Args:
        created_at: Podcast creation timestamp.

    Returns:
        A UTC-naive update timestamp.
    """

    analytical_end = (
        datetime.fromisoformat(config.ANALYTICAL_END_DATE)
        + timedelta(days=1)
        - timedelta(seconds=1)
    )

    if created_at >= analytical_end:
        return created_at

    return random_timestamp(
        created_at,
        analytical_end,
    )


# ---------------------------------------------------------------------------
# Podcast generation
# ---------------------------------------------------------------------------

def generate_podcast() -> dict:
    """
    Generate a single podcast record.

    Returns:
        A dictionary representing one podcast.
    """

    created_at = generate_created_at()

    return {
        "podcast_id": generate_uuid(),
        "podcast_title": generate_podcast_title(),
        "publisher_name": generate_publisher_name(),
        "category": generate_category(),
        "language": generate_language(),
        "country": generate_country(),
        "is_active": generate_is_active(),
        "created_at": created_at,
        "updated_at": generate_updated_at(created_at),
    }


def generate_podcasts(
    count: int | None = None,
) -> list[dict]:
    """
    Generate synthetic podcast records.

    Args:
        count: Number of podcasts to generate. If None, the configured
            row count is used.

    Returns:
        A list of podcast dictionaries.
    """

    if count is None:
        count = config.FIXED_ROW_COUNTS["podcasts"]

    if count < 0:
        raise ValueError("count cannot be negative")

    podcasts = []

    for _ in range(count):
        podcasts.append(
            generate_podcast()
        )

    return podcasts