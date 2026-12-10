"""
Artist data generator for Pulse Music Analytics.

This module generates synthetic artist records for the source.artists table.
It is responsible only for generating artist data; file output and database
loading are handled elsewhere.
"""

from . import config
import numpy as np
import random
from datetime import date, datetime, timedelta
from .data_structures import artists_catalog
from .utils import (
    generate_uuid,
    random_date,
)

# config imports
artist_catalog = artists_catalog.artists_by_genre
genres = artists_catalog.GENRES
countries = artists_catalog.COUNTRIES
country_probabilities = artists_catalog.country_probabilities

# Fixed data structure
primary_genres = {
    "pop": "Pop",
    "hip_hop": "Hip-Hop",
    "rock": "Rock",
    "r_and_b": "R&B",
    "electronic": "Electronic",
    "country": "Country",
    "jazz": "Jazz",
    "classical": "Classical",
    "reggae": "Reggae",
    "latin": "Latin",
    "afrobeats": "Afrobeats",
    "alternative": "Alternative",
    "metal": "Metal",
}

# Temporary data structures
artist_data = {}
p_genre = {}


# =============================================================================
# ARTIST NAME GENERATOR
# =============================================================================


def generate_artist_name():
    genre_key = np.random.choice(list(artist_catalog.keys()))
    artist_data["genre_key"] = genre_key
    p_genre["genre"] = primary_genres[genre_key]
    name_type = np.random.choice(list(artist_catalog[genre_key]))

    if name_type == "proper_name":
        first_name = np.random.choice(
            artist_catalog[genre_key][name_type]["first_name"]
        )
        last_name = np.random.choice(artist_catalog[genre_key][name_type]["last_name"])
        artist_name = f"{first_name} {last_name}"
    else:
        artist_name = np.random.choice(artist_catalog[genre_key][name_type])

    return artist_name


# =============================================================================
# GENERATE COUNTRY
# =============================================================================


def generate_country():

    prob_key = artist_data["genre_key"]
    country = np.random.choice(countries, p=country_probabilities[prob_key])

    return country


# =============================================================================
# IS ACTIVE HELPER FUNCTION
# =============================================================================


def generate_active_dates(is_active: bool) -> tuple[date, date]:
    """
    Generate (active_start_date, active_end_date) for an artist.

    Active durations follow a distribution centered around 10-20 years
    (mean 15 years, std 5 years, clipped to 1-40 years) with catalog
    start floor enforcement.
    """
    catalog_start = date.fromisoformat(config.CATALOG_START_DATE)
    today = date.today()

    duration_years = float(np.clip(np.random.normal(loc=15.0, scale=5.0), 1.0, 40.0))
    duration_days = max(1, int(round(duration_years * 365.25)))

    if is_active:
        active_end_date = today
        candidate_start = active_end_date - timedelta(days=duration_days)
        active_start_date = max(candidate_start, catalog_start)
        if active_start_date >= active_end_date:
            active_start_date = active_end_date - timedelta(days=1)
    else:
        latest_start = max(catalog_start, today - timedelta(days=365))
        active_start_date = random_date(catalog_start, latest_start)
        max_end_date = today - timedelta(days=1)

        if active_start_date >= max_end_date:
            active_start_date = max_end_date - timedelta(days=1)
            active_end_date = max_end_date
        else:
            candidate_end = active_start_date + timedelta(days=duration_days)
            active_end_date = min(candidate_end, max_end_date)
            if active_end_date <= active_start_date:
                active_end_date = active_start_date + timedelta(days=1)

    return active_start_date, active_end_date


def generate_is_active() -> bool:
    """
    Generate the artist's active status using the configured
    active-rate distribution.
    """

    return random.random() < config.ACTIVE_RATES["artists"]


# =============================================================================
# CREATED_AT & UPDATED_AT HELPER FUNCTIONS
# =============================================================================


def generate_created_at() -> datetime:
    """
    Generate an artist creation timestamp.

    Artists may have been added to the platform from the beginning
    of the catalog period through the end of the analytical period.
    """

    start_date = date.fromisoformat(config.CATALOG_START_DATE)

    end_date = date.fromisoformat(config.ANALYTICAL_END_DATE)

    created_date = random_date(
        start_date,
        end_date,
    )

    base_datetime = datetime.combine(
        created_date,
        datetime.min.time(),
    )

    random_seconds = random.randint(
        0,
        86_399,
    )

    return base_datetime + timedelta(seconds=random_seconds)


def generate_updated_at(created_at: datetime) -> datetime:
    """
    Generate an updated timestamp that is equal to or later than
    the creation timestamp.
    """

    end_date = date.fromisoformat(config.ANALYTICAL_END_DATE)

    end_datetime = datetime.combine(
        end_date,
        datetime.max.time(),
    )

    if created_at >= end_datetime:
        return created_at

    total_seconds = int((end_datetime - created_at).total_seconds())

    random_seconds = random.randint(
        0,
        total_seconds,
    )

    return created_at + timedelta(seconds=random_seconds)


# =============================================================================
# GENERATE SINGLE ARTIST FUNCTION
# =============================================================================


def generate_artist():
    """
    Generate a single artist record
    ----------
    Returns dictionary
    """
    created_at = generate_created_at()
    is_active = generate_is_active()
    active_start_date, active_end_date = generate_active_dates(is_active)

    artist = {
        "artist_id": generate_uuid(),
        "artist_name": generate_artist_name(),
        "country": generate_country(),
        "primary_genre": p_genre["genre"],
        "is_active": is_active,
        "active_start_date": active_start_date,
        "active_end_date": active_end_date,
        "created_at": created_at,
        "updated_at": generate_updated_at(created_at),
    }

    return artist


# =============================================================================
# ARTIST GENERATOR
# =============================================================================


def generate_artists(count: int | None = None) -> list[dict]:
    """
    Generate synthetic artist records.

    Parameters
    ----------
    count:
        Number of artists to generate. If omitted, the value defined
        in config.FIXED_ROW_COUNTS["artists"] is used.

    Returns
    -------
    list[dict]
        Generated artist records.
    """
    if count is None:
        count = config.FIXED_ROW_COUNTS["artists"]

    artists = []

    for a in range(1, count + 1):
        artist = generate_artist()
        artists.append(artist)

    return artists
