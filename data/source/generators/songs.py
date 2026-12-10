"""
Song data generator for Pulse Music Analytics.

This module generates synthetic song records for the source.songs table.

Songs depend on artists and may optionally depend on albums. The generator
therefore receives previously generated artist and album records and creates
valid relationships between them.

File output and database loading are handled elsewhere.
"""

import random
import numpy as np
from datetime import date, datetime, timedelta

from . import config
from . import artists as ar
from . import albums as al
from .data_structures import songs_catalog
from .utils import (
    generate_uuid,
    random_choice,
    random_date,
)

# Full songs catalog organized by genre
song_catalog = songs_catalog.songs_catalog

# artist and albums
artists = ar.generate_artists(count=30)
albums = al.generate_albums(artists=artists, count=30)

# Corrected genres
corrected_genres = config.corrected_genres

# Correct Artist Genre to work with keys and assign a record label
for artist in artists:
    # Map the primary genre to the corresponding value in the genres dictionary
    target_genre = artist["primary_genre"]
    # Update the primary_genre to the corresponding value in the genres dictionary
    artist["primary_genre"] = target_genre

# =============================================================================
# GENERATION SETTINGS
# =============================================================================

GENRE_MISSING_RATE = 0.03

ALBUM_ASSOCIATION_RATE = 0.85

RELEASE_DATE_MISSING_RATE = 0.02

PRE_RELEASE_SINGLE_RATE = 0.15

MIN_DURATION_SECONDS = 90
MAX_DURATION_SECONDS = 480

# =============================================================================
# HELPER FUNCTIONS
# =============================================================================


def _parse_date(value: date | datetime | str) -> date:
    if isinstance(value, datetime):
        return value.date()
    if isinstance(value, date):
        return value
    return date.fromisoformat(value)


def generate_duration_seconds() -> int:
    """
    Generate a realistic song duration in seconds.
    """

    return random.randint(
        MIN_DURATION_SECONDS,
        MAX_DURATION_SECONDS,
    )


def generate_release_date(album: dict | None = None) -> date | None:
    """
    Generate a song release date.

    When associated with an album that has a release date, most songs match
    the album's release date, while a controlled fraction release 1-4 months
    (30-120 days) prior as pre-release singles. Otherwise, release dates fall
    within the catalog period through the end of the analytical period.

    A controlled percentage of release dates are intentionally missing.
    """
    if random.random() < RELEASE_DATE_MISSING_RATE:
        return None

    catalog_start = date.fromisoformat(config.CATALOG_START_DATE)
    analytical_end = date.fromisoformat(config.ANALYTICAL_END_DATE)

    if album is not None and album.get("release_date") is not None:
        album_release = _parse_date(album["release_date"])

        if random.random() < PRE_RELEASE_SINGLE_RATE:
            lead_days = int(np.random.randint(30, 121))
            candidate_date = album_release - timedelta(days=lead_days)
            return max(candidate_date, catalog_start)

        return album_release

    return random_date(
        catalog_start,
        analytical_end,
    )


def generate_explicit() -> bool:
    """
    Generate whether a song contains explicit content.
    """

    return random.random() < config.EXPLICIT_SONG_RATE


def generate_is_active() -> bool:
    """
    Generate the song's active status using the configured
    active-rate distribution.
    """

    return random.random() < config.ACTIVE_RATES["songs"]


def generate_created_at(
    release_date: date | None,
) -> datetime:
    """
    Generate the song record creation timestamp.

    When a release date is available, the record is created on or
    after the release date. When the release date is missing, the
    timestamp is generated within the platform catalog period.
    """

    if release_date is not None:
        start_date = release_date
    else:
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


def generate_updated_at(
    created_at: datetime,
) -> datetime:
    """
    Generate an updated timestamp that is equal to or later than
    the song creation timestamp.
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


def build_albums_by_artist(
    albums: list[dict],
) -> dict:
    """
    Build an in-memory lookup of albums grouped by artist_id.

    This allows the song generator to select an album belonging
    to the same artist assigned to the song.
    """

    albums_by_artist = {}

    for album in albums:

        artist_id = album["artist_id"]

        if artist_id not in albums_by_artist:
            albums_by_artist[artist_id] = []

        albums_by_artist[artist_id].append(album)

    return albums_by_artist


def generate_album_id(
    artist_id,
    albums_by_artist: dict,
):
    """
    Select an album belonging to the specified artist.

    Returns None when the artist has no albums or when the song
    is generated as a standalone release.
    """

    if random.random() >= ALBUM_ASSOCIATION_RATE:
        return None

    artist_albums = albums_by_artist.get(
        artist_id,
        [],
    )

    if not artist_albums:
        return None

    album = random_choice(artist_albums)

    return album["album_id"]


# =============================================================================
# SONG GENERATOR
# =============================================================================


def generate_songs(artists, albums, count=None) -> list[dict]:
    """
    Generate songs based on the provided artists and albums.
    """

    if count is None:
        count = config.FIXED_ROW_COUNTS["songs"]
    # Raise exception if artists is empty
    if not artists:
        raise ValueError("artists cannot be empty")
    # Raise exception if albums is empty
    if not albums:
        raise ValueError("albums cannot be empty")

    # Initialize an empty list to hold the generated songs
    songs = []
    albums_by_artist = build_albums_by_artist(albums)
    albums_by_id = {album["album_id"]: album for album in albums}

    for _ in range(count):

        # Select a random artist and thier ID
        artist = np.random.choice(artists)
        artist_id = artist["artist_id"]

        album_id = generate_album_id(
            artist_id,
            albums_by_artist,
        )
        album = albums_by_id.get(album_id) if album_id is not None else None

        # Generate date and timestamps
        release_date = generate_release_date(album=album)
        created_at = generate_created_at(release_date)

        # Select song title based on genre
        artist_genre = artist["primary_genre"]
        song_title = np.random.choice(song_catalog[artist_genre])

        # Create the song record
        song = {
            "song_id": generate_uuid(),
            "song_title": song_title,
            "genre": artist_genre,
            "duration_seconds": generate_duration_seconds(),
            "release_date": release_date,
            "explicit": generate_explicit(),
            "artist_id": artist_id,
            "album_id": album_id,
            "is_active": generate_is_active(),
            "created_at": created_at,
            "updated_at": generate_updated_at(created_at),
        }

        # Append song to songs list
        songs.append(song)

    return songs
