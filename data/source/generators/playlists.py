"""
Generate synthetic playlist data for the Pulse Music Analytics source database.

This module generates clean playlist master data that conforms to the
source.playlists table structure and maintains valid relationships with
the users table.

Intentional data-quality anomalies such as invalid playlist types,
duplicate records, whitespace issues, and inconsistent ownership should
be introduced separately during the raw/staging data-quality process.
"""

import random
from datetime import datetime, timedelta

from . import config
from .utils import (
    generate_uuid,
    random_choice,
    random_date,
    random_nullable_choice,
    random_timestamp,
    weighted_choice,
)


# ---------------------------------------------------------------------------
# Playlist-specific configuration
# ---------------------------------------------------------------------------

PLAYLIST_DESCRIPTION_MISSING_RATE = config.MISSING_VALUE_RATES[
    "playlist_description"
]

PUBLIC_PLAYLIST_RATE = 0.65

# User playlists should normally have an owner.
# Platform-managed playlists can be ownerless.
USER_PLAYLIST_OWNER_RATE = 0.98

# Small proportion of platform-managed playlists can still have an owner.
# This represents unusual but valid operational records.
PLATFORM_PLAYLIST_OWNER_RATE = 0.05

PLAYLIST_NAME_PREFIXES = [
    "My",
    "The",
    "Best",
    "Ultimate",
    "Favorite",
    "Chill",
    "Daily",
    "Weekend",
    "Late Night",
    "Morning",
    "Workout",
    "Road Trip",
    "Party",
    "Summer",
    "Study",
    "Focus",
    "Discover",
    "Throwback",
    "Feel Good",
    "New",
]

PLAYLIST_NAME_THEMES = [
    "Hits",
    "Vibes",
    "Mix",
    "Playlist",
    "Collection",
    "Favorites",
    "Essentials",
    "Anthems",
    "Classics",
    "Sessions",
    "Sounds",
    "Jams",
    "Tracks",
    "Tunes",
    "Moments",
    "Mood",
    "Rotation",
    "Selection",
    "Soundtrack",
    "Picks",
]

PLAYLIST_DESCRIPTION_TEMPLATES = [
    "A collection of songs for every moment.",
    "A mix of tracks worth listening to again and again.",
    "Songs selected for a great listening experience.",
    "A hand-picked collection of favorite tracks.",
    "A playlist for relaxing, working, and everything in between.",
    "The perfect mix for your day.",
    "A collection of songs brought together by a shared mood.",
    "A rotating selection of tracks to keep things fresh.",
    "A selection of popular songs and personal favorites.",
    "A curated mix of tracks for any occasion.",
]

EDITORIAL_NAME_PREFIXES = [
    "Pulse",
    "Pulse Music",
    "Pulse Editorial",
    "Editor's",
    "Today's",
    "Weekly",
    "Global",
    "Fresh",
    "Featured",
    "Trending",
]

ALGORITHMIC_NAME_PREFIXES = [
    "Discover",
    "Daily",
    "Your",
    "Made For You",
    "Recommended",
    "Personalized",
    "Mix",
    "Smart",
]

ALGORITHMIC_NAME_THEMES = [
    "Mix",
    "Discoveries",
    "Daily Mix",
    "Recommendations",
    "Favorites",
    "Rotation",
    "Radio",
    "Collection",
]


# ---------------------------------------------------------------------------
# Playlist name generation
# ---------------------------------------------------------------------------

def generate_user_playlist_name() -> str:
    """
    Generate a name for a user-created playlist.

    Returns:
        A synthetic user playlist name.
    """

    prefix = random_choice(PLAYLIST_NAME_PREFIXES)
    theme = random_choice(PLAYLIST_NAME_THEMES)

    return f"{prefix} {theme}"


def generate_editorial_playlist_name() -> str:
    """
    Generate a name for an editorial playlist.

    Returns:
        A synthetic editorial playlist name.
    """

    prefix = random_choice(EDITORIAL_NAME_PREFIXES)
    theme = random_choice(PLAYLIST_NAME_THEMES)

    return f"{prefix}: {theme}"


def generate_algorithmic_playlist_name() -> str:
    """
    Generate a name for an algorithmically generated playlist.

    Returns:
        A synthetic algorithmic playlist name.
    """

    prefix = random_choice(ALGORITHMIC_NAME_PREFIXES)
    theme = random_choice(ALGORITHMIC_NAME_THEMES)

    return f"{prefix} {theme}"


def generate_playlist_name(playlist_type: str) -> str:
    """
    Generate a playlist name based on playlist type.

    Args:
        playlist_type: Playlist classification.

    Returns:
        A synthetic playlist name.
    """

    if playlist_type == "User":
        return generate_user_playlist_name()

    if playlist_type == "Editorial":
        return generate_editorial_playlist_name()

    if playlist_type == "Algorithmic":
        return generate_algorithmic_playlist_name()

    raise ValueError(f"Unsupported playlist type: {playlist_type}")


# ---------------------------------------------------------------------------
# Playlist description generation
# ---------------------------------------------------------------------------

def generate_playlist_description() -> str | None:
    """
    Generate an optional playlist description.

    Returns:
        A synthetic description or None.
    """

    return random_nullable_choice(
        PLAYLIST_DESCRIPTION_TEMPLATES,
        PLAYLIST_DESCRIPTION_MISSING_RATE,
    )


# ---------------------------------------------------------------------------
# Playlist type generation
# ---------------------------------------------------------------------------

def generate_playlist_type() -> str:
    """
    Generate a playlist type using the configured distribution.

    Returns:
        One of the configured playlist types.
    """

    return weighted_choice(config.PLAYLIST_TYPE_WEIGHTS)


# ---------------------------------------------------------------------------
# Playlist ownership generation
# ---------------------------------------------------------------------------

def generate_user_id(
    playlist_type: str,
    users: list[dict],
):
    """
    Select an owner for the playlist.

    User-created playlists should normally have an owner. Platform-managed
    playlists are usually ownerless but may occasionally contain a user ID
    to represent unusual operational records.

    Args:
        playlist_type: Playlist classification.
        users: Previously generated users.

    Returns:
        A user UUID or None.
    """

    if not users:
        return None

    if playlist_type == "User":
        if random.random() < USER_PLAYLIST_OWNER_RATE:
            user = random_choice(users)
            return user["user_id"]

        return None

    if random.random() < PLATFORM_PLAYLIST_OWNER_RATE:
        user = random_choice(users)
        return user["user_id"]

    return None


# ---------------------------------------------------------------------------
# Public/private status generation
# ---------------------------------------------------------------------------

def generate_is_public(playlist_type: str) -> bool:
    """
    Generate the public visibility status of a playlist.

    Platform-managed playlists are normally public. User-created playlists
    follow the configured public playlist rate.

    Args:
        playlist_type: Playlist classification.

    Returns:
        True if the playlist is public, otherwise False.
    """

    if playlist_type in {"Editorial", "Algorithmic"}:
        return True

    return random.random() < PUBLIC_PLAYLIST_RATE


# ---------------------------------------------------------------------------
# Timestamp generation
# ---------------------------------------------------------------------------

def generate_created_at() -> datetime:
    """
    Generate a playlist creation timestamp.

    Returns:
        A UTC-naive datetime suitable for the source TIMESTAMPTZ column.
    """

    platform_start = datetime.fromisoformat(
        config.PLATFORM_LAUNCH_DATE
    )

    analytical_end = datetime.fromisoformat(
        config.ANALYTICAL_END_DATE
    ) + timedelta(days=1) - timedelta(seconds=1)

    return random_timestamp(
        platform_start,
        analytical_end,
    )


def generate_updated_at(created_at: datetime) -> datetime:
    """
    Generate a playlist updated timestamp that is not earlier than creation.

    Args:
        created_at: Playlist creation timestamp.

    Returns:
        A UTC-naive update timestamp.
    """

    analytical_end = datetime.fromisoformat(
        config.ANALYTICAL_END_DATE
    ) + timedelta(days=1) - timedelta(seconds=1)

    if created_at >= analytical_end:
        return created_at

    return random_timestamp(
        created_at,
        analytical_end,
    )


# ---------------------------------------------------------------------------
# Playlist generation
# ---------------------------------------------------------------------------

def generate_playlist(
    users: list[dict],
) -> dict:
    """
    Generate a single playlist record.

    Args:
        users: Previously generated user records.

    Returns:
        A dictionary representing one playlist.
    """

    playlist_type = generate_playlist_type()
    created_at = generate_created_at()

    return {
        "playlist_id": generate_uuid(),
        "playlist_name": generate_playlist_name(playlist_type),
        "playlist_description": generate_playlist_description(),
        "playlist_type": playlist_type,
        "user_id": generate_user_id(
            playlist_type,
            users,
        ),
        "is_public": generate_is_public(playlist_type),
        "created_at": created_at,
        "updated_at": generate_updated_at(created_at),
    }


def generate_playlists(
    users: list[dict],
    count: int | None = None,
) -> list[dict]:
    """
    Generate synthetic playlist records.

    Args:
        users: Previously generated user records.
        count: Number of playlists to generate. If None, the configured
            row count is used.

    Returns:
        A list of playlist dictionaries.
    """

    if count is None:
        count = config.FIXED_ROW_COUNTS["playlists"]

    if count < 0:
        raise ValueError("count cannot be negative")

    if not users:
        raise ValueError(
            "users cannot be empty because playlists may require user ownership"
        )

    playlists = []

    for _ in range(count):
        playlists.append(
            generate_playlist(users)
        )

    return playlists