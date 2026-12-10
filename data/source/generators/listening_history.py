"""
Generate synthetic listening history data for the Pulse Music Analytics
source database.

This module generates song playback transaction data that conforms to
the source.listening_history table structure and maintains valid
relationships with the users, songs, and playlists tables.

Listening events are generated primarily across the analytical period
(2023-2025).

Intentional data-quality anomalies such as future timestamps,
invalid source values, duplicate playback events, excessive playback
durations, contradictory completion/skipping indicators, missing
playlist identifiers, and orphaned identifiers should be introduced
separately during the raw/staging data-quality process.
"""

import random
from datetime import datetime, timedelta

from . import config
from .utils import (
    generate_uuid,
    random_choice,
    random_integer,
    random_timestamp,
    weighted_choice,
)


# ---------------------------------------------------------------------------
# Listening history-specific configuration
# ---------------------------------------------------------------------------

DEVICE_TYPE_MISSING_RATE = 0.02

PLAYLIST_SOURCE_TYPES = {
    "Playlist",
}

PLAYLIST_ASSOCIATION_RATE = 0.95

SKIPPED_RATE = config.SKIPPED_PLAYBACK_RATE

COMPLETION_THRESHOLD = config.COMPLETION_THRESHOLD

MIN_SECONDS_PLAYED = 0


# ---------------------------------------------------------------------------
# Timestamp generation
# ---------------------------------------------------------------------------

def generate_playback_timestamp() -> datetime:
    """
    Generate a playback timestamp within the analytical period.

    Returns:
        A UTC-naive playback timestamp.
    """

    analytical_start = datetime.fromisoformat(
        config.ANALYTICAL_START_DATE
    )

    analytical_end = (
        datetime.fromisoformat(config.ANALYTICAL_END_DATE)
        + timedelta(days=1)
        - timedelta(seconds=1)
    )

    return random_timestamp(
        analytical_start,
        analytical_end,
    )


# ---------------------------------------------------------------------------
# Device generation
# ---------------------------------------------------------------------------

def generate_device_type() -> str | None:
    """
    Generate the device used for playback.

    Returns:
        A device type or None.
    """

    if random.random() < DEVICE_TYPE_MISSING_RATE:
        return None

    return weighted_choice(config.DEVICE_TYPE_WEIGHTS)


# ---------------------------------------------------------------------------
# Playback source generation
# ---------------------------------------------------------------------------

def generate_source_type() -> str:
    """
    Generate the source from which playback was initiated.

    Returns:
        A configured music playback source type.
    """

    return weighted_choice(
        config.MUSIC_SOURCE_TYPE_WEIGHTS
    )


# ---------------------------------------------------------------------------
# Playlist association
# ---------------------------------------------------------------------------

def generate_playlist_id(
    source_type: str,
    playlists: list[dict],
):
    """
    Generate an optional playlist identifier.

    Playlist-originated playback events normally have a playlist ID.
    Playback originating from other sources normally has no playlist ID.

    Args:
        source_type: Playback source type.
        playlists: Previously generated playlist records.

    Returns:
        A playlist UUID or None.
    """

    if not playlists:
        return None

    if source_type in PLAYLIST_SOURCE_TYPES:
        if random.random() < PLAYLIST_ASSOCIATION_RATE:
            playlist = random_choice(playlists)
            return playlist["playlist_id"]

        return None

    return None


# ---------------------------------------------------------------------------
# Playback duration generation
# ---------------------------------------------------------------------------

def generate_seconds_played(
    song: dict,
) -> int:
    """
    Generate the number of seconds played for a song.

    The clean source dataset ensures that playback duration does not
    exceed the associated song duration.

    Args:
        song: Song record being played.

    Returns:
        Number of seconds played.
    """

    song_duration = song["duration_seconds"]

    if song_duration <= 0:
        raise ValueError(
            "song duration must be greater than zero"
        )

    # Most plays should represent meaningful listening activity.
    minimum_playback = min(
        5,
        song_duration,
    )

    return random_integer(
        minimum_playback,
        song_duration,
    )


# ---------------------------------------------------------------------------
# Completion generation
# ---------------------------------------------------------------------------

def generate_completed(
    seconds_played: int,
    song: dict,
) -> bool:
    """
    Determine whether a playback event is considered completed.

    Completion is based on the configured completion threshold and
    the proportion of the song that was played.

    Args:
        seconds_played: Number of seconds listened.
        song: Song record being played.

    Returns:
        True if the completion threshold was met.
    """

    song_duration = song["duration_seconds"]

    if song_duration <= 0:
        return False

    listening_ratio = seconds_played / song_duration

    return listening_ratio >= COMPLETION_THRESHOLD


# ---------------------------------------------------------------------------
# Skip generation
# ---------------------------------------------------------------------------

def generate_skipped(
    completed: bool,
) -> bool:
    """
    Generate the skipped indicator.

    Completed plays are not marked as skipped in the clean dataset.
    Non-completed plays have a configured probability of being skipped.

    Args:
        completed: Whether the playback was completed.

    Returns:
        True if the playback was skipped, otherwise False.
    """

    if completed:
        return False

    return random.random() < SKIPPED_RATE


# ---------------------------------------------------------------------------
# User selection
# ---------------------------------------------------------------------------

def select_user(
    users: list[dict],
) -> dict:
    """
    Select a user for a playback event.

    Args:
        users: Previously generated user records.

    Returns:
        A user dictionary.
    """

    if not users:
        raise ValueError(
            "users cannot be empty when generating listening history"
        )

    return random_choice(users)


# ---------------------------------------------------------------------------
# Song selection
# ---------------------------------------------------------------------------

def select_song(
    songs: list[dict],
) -> dict:
    """
    Select a song for a playback event.

    Args:
        songs: Previously generated song records.

    Returns:
        A song dictionary.
    """

    if not songs:
        raise ValueError(
            "songs cannot be empty when generating listening history"
        )

    return random_choice(songs)


# ---------------------------------------------------------------------------
# Listening event generation
# ---------------------------------------------------------------------------

def generate_listening_event(
    users: list[dict],
    songs: list[dict],
    playlists: list[dict],
) -> dict:
    """
    Generate a single song playback event.

    Args:
        users: Previously generated user records.
        songs: Previously generated song records.
        playlists: Previously generated playlist records.

    Returns:
        A dictionary representing one listening-history record.
    """

    user = select_user(users)
    song = select_song(songs)

    playback_timestamp = generate_playback_timestamp()
    seconds_played = generate_seconds_played(song)

    source_type = generate_source_type()
    device_type = generate_device_type()

    completed = generate_completed(
        seconds_played,
        song,
    )

    skipped = generate_skipped(
        completed,
    )

    playlist_id = generate_playlist_id(
        source_type,
        playlists,
    )

    return {
        "playback_id": generate_uuid(),
        "playback_timestamp": playback_timestamp,
        "seconds_played": seconds_played,
        "device_type": device_type,
        "source_type": source_type,
        "user_id": user["user_id"],
        "song_id": song["song_id"],
        "playlist_id": playlist_id,
        "completed": completed,
        "skipped": skipped,
        "created_at": playback_timestamp,
    }


# ---------------------------------------------------------------------------
# Listening history generation
# ---------------------------------------------------------------------------

def generate_listening_history(
    users: list[dict],
    songs: list[dict],
    playlists: list[dict],
    count: int | None = None,
) -> list[dict]:
    """
    Generate synthetic listening-history records.

    Args:
        users: Previously generated user records.
        songs: Previously generated song records.
        playlists: Previously generated playlist records.
        count: Number of playback events to generate. If None, the
            configured row count is used.

    Returns:
        A list of listening-history dictionaries.
    """

    if count is None:
        count = config.FIXED_ROW_COUNTS["listening_history"]

    if count < 0:
        raise ValueError("count cannot be negative")

    if not users:
        raise ValueError(
            "users cannot be empty when generating listening history"
        )

    if not songs:
        raise ValueError(
            "songs cannot be empty when generating listening history"
        )

    if not playlists:
        raise ValueError(
            "playlists cannot be empty when generating listening history"
        )

    listening_history = []

    for _ in range(count):
        listening_history.append(
            generate_listening_event(
                users,
                songs,
                playlists,
            )
        )

    return listening_history