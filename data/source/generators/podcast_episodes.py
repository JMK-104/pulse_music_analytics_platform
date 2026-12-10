"""
Generate synthetic podcast episode data for the Pulse Music Analytics
source database.

This module generates clean podcast episode master data that conforms
to the source.podcast_episodes table structure and maintains valid
relationships with the podcasts table.

Episode distribution is intentionally long-tailed: a small number of
podcasts have many episodes, while most podcasts have fewer episodes.

Intentional data-quality anomalies such as future release dates,
duplicate episodes, invalid durations, whitespace issues, and
incorrect episode sequences should be introduced separately during
the raw/staging data-quality process.
"""

import random
from datetime import date, datetime, timedelta

from . import config
from .utils import (
    generate_uuid,
    random_choice,
    random_integer,
    random_timestamp,
)


EPISODE_NUMBER_MISSING_RATE = config.MISSING_VALUE_RATES["episode_number"]
EXPLICIT_RATE = config.EXPLICIT_EPISODE_RATE
ACTIVE_RATE = config.ACTIVE_RATES["podcast_episodes"]

MIN_EPISODE_DURATION_SECONDS = 300
MAX_EPISODE_DURATION_SECONDS = 7_200

MIN_EPISODE_RELEASE_DATE = date.fromisoformat(
    config.CATALOG_START_DATE
)
MAX_EPISODE_RELEASE_DATE = date.fromisoformat(
    config.ANALYTICAL_END_DATE
)

# Controls how strongly episode production is concentrated among
# popular/prolific podcasts.
PODCAST_ACTIVITY_SHAPE = 1.35

EPISODE_TITLE_PREFIXES = [
    "The",
    "Why",
    "How",
    "Understanding",
    "Exploring",
    "The Story of",
    "Inside",
    "A Guide to",
    "The Future of",
    "The Rise of",
    "The History of",
    "Behind the",
    "Conversations About",
    "Lessons From",
    "What We Know About",
]

EPISODE_TITLE_THEMES = [
    "Technology",
    "Business",
    "Culture",
    "Music",
    "Science",
    "Success",
    "Leadership",
    "Creativity",
    "Innovation",
    "History",
    "Society",
    "Media",
    "Health",
    "The Future",
    "Modern Life",
    "Change",
    "Discovery",
    "Ideas",
    "The Industry",
    "The World",
]


def generate_episode_title() -> str:
    """
    Generate a plausible podcast episode title.
    """
    prefix = random_choice(EPISODE_TITLE_PREFIXES)
    theme = random_choice(EPISODE_TITLE_THEMES)

    return f"{prefix} {theme}"


def generate_duration_seconds() -> int:
    """
    Generate a realistic podcast episode duration.

    Durations range from 5 minutes to 2 hours.
    """
    return random_integer(
        MIN_EPISODE_DURATION_SECONDS,
        MAX_EPISODE_DURATION_SECONDS,
    )


def generate_is_explicit() -> bool:
    """
    Generate the explicit-content indicator.
    """
    return random.random() < EXPLICIT_RATE


def generate_is_active() -> bool:
    """
    Generate the active-status indicator.
    """
    return random.random() < ACTIVE_RATE


def generate_episode_number(sequence_number: int) -> int | None:
    """
    Generate an episode number.

    Episode numbers normally follow the podcast's chronological
    sequence. A small percentage are intentionally left NULL to
    represent missing source data.
    """
    if random.random() < EPISODE_NUMBER_MISSING_RATE:
        return None

    return sequence_number


def generate_podcast_episode_counts(
    podcast_count: int,
    total_episodes: int,
) -> list[int]:
    """
    Generate a long-tail distribution of episodes across podcasts.

    Every podcast receives at least one episode. Remaining episodes
    are distributed using a weighted process so that a relatively
    small number of podcasts become prolific while most podcasts
    receive comparatively few episodes.

    Returns:
        A list containing the number of episodes assigned to each
        podcast.
    """
    if podcast_count <= 0:
        raise ValueError("podcast_count must be greater than zero")

    if total_episodes < podcast_count:
        raise ValueError(
            "total_episodes must be at least podcast_count"
        )

    # Give every podcast at least one episode.
    episode_counts = [1] * podcast_count

    remaining_episodes = total_episodes - podcast_count

    if remaining_episodes == 0:
        return episode_counts

    # Generate a weight for each podcast.
    #
    # random.paretovariate() produces a heavy-tailed distribution,
    # which is appropriate for modeling podcast popularity/activity.
    weights = [
        random.paretovariate(PODCAST_ACTIVITY_SHAPE)
        for _ in range(podcast_count)
    ]

    total_weight = sum(weights)

    # Convert weights into expected additional episode counts.
    expected_counts = [
        (weight / total_weight) * remaining_episodes
        for weight in weights
    ]

    # Start with the integer portion.
    allocated = [
        int(expected_count)
        for expected_count in expected_counts
    ]

    for index, additional_count in enumerate(allocated):
        episode_counts[index] += additional_count

    # Account for rounding down.
    allocated_total = sum(allocated)
    remaining_after_rounding = (
        remaining_episodes - allocated_total
    )

    # Distribute the remaining episodes according to the same
    # popularity weights.
    for _ in range(remaining_after_rounding):
        selected_index = random.choices(
            range(podcast_count),
            weights=weights,
            k=1,
        )[0]

        episode_counts[selected_index] += 1

    return episode_counts


def generate_episode_release_dates(
    episode_count: int,
) -> list[date]:
    """
    Generate chronological release dates for one podcast.

    Episodes are released sequentially, with irregular intervals
    between releases. The final release date is constrained to the
    analytical period.
    """
    if episode_count <= 0:
        return []

    available_days = (
        MAX_EPISODE_RELEASE_DATE - MIN_EPISODE_RELEASE_DATE
    ).days

    # If a podcast has more episodes than available days, multiple
    # episodes may technically be released on the same day.
    if episode_count > available_days:
        dates = [
            MIN_EPISODE_RELEASE_DATE
            + timedelta(
                days=random_integer(0, available_days)
            )
            for _ in range(episode_count)
        ]

        dates.sort()
        return dates

    dates = []

    current_date = MIN_EPISODE_RELEASE_DATE

    for episode_index in range(episode_count):
        episodes_remaining = episode_count - episode_index - 1

        latest_possible_date = (
            MAX_EPISODE_RELEASE_DATE
            - timedelta(days=episodes_remaining)
        )

        if current_date > latest_possible_date:
            current_date = latest_possible_date

        release_date = current_date

        dates.append(release_date)

        if episode_index < episode_count - 1:
            max_gap = (
                latest_possible_date - release_date
            ).days

            if max_gap > 0:
                # Most podcasts release episodes every few days
                # or weeks, with occasional larger gaps.
                gap = min(
                    random_integer(1, 45),
                    max_gap,
                )
                current_date = release_date + timedelta(
                    days=gap
                )
            else:
                current_date = release_date

    return dates


def generate_created_at(release_date: date) -> datetime:
    """
    Generate a creation timestamp on or after the episode release date.
    """
    release_datetime = datetime.combine(
        release_date,
        datetime.min.time(),
    )

    analytical_end = (
        datetime.fromisoformat(config.ANALYTICAL_END_DATE)
        + timedelta(days=1)
        - timedelta(seconds=1)
    )

    if release_datetime >= analytical_end:
        return release_datetime

    return random_timestamp(
        release_datetime,
        analytical_end,
    )


def generate_updated_at(created_at: datetime) -> datetime:
    """
    Generate an update timestamp on or after created_at.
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


def generate_podcast_episode(
    podcast: dict,
    episode_number: int,
    release_date: date,
) -> dict:
    """
    Generate one podcast episode.
    """
    created_at = generate_created_at(release_date)

    return {
        "episode_id": generate_uuid(),
        "episode_title": generate_episode_title(),
        "release_date": release_date,
        "duration_seconds": generate_duration_seconds(),
        "episode_number": generate_episode_number(
            episode_number
        ),
        "is_explicit": generate_is_explicit(),
        "podcast_id": podcast["podcast_id"],
        "is_active": generate_is_active(),
        "created_at": created_at,
        "updated_at": generate_updated_at(created_at),
    }


def generate_podcast_episodes(
    podcasts: list[dict],
    count: int | None = None,
) -> list[dict]:
    """
    Generate podcast episodes for the supplied podcasts.

    Episodes are distributed across podcasts using a long-tail
    activity model. Each podcast receives at least one episode.
    """
    if count is None:
        count = config.FIXED_ROW_COUNTS["podcast_episodes"]

    if count < 0:
        raise ValueError("count cannot be negative")

    if not podcasts:
        raise ValueError(
            "podcasts cannot be empty when generating "
            "podcast episodes"
        )

    if count < len(podcasts):
        raise ValueError(
            "podcast episode count must be at least the number "
            "of podcasts"
        )

    episode_counts = generate_podcast_episode_counts(
        podcast_count=len(podcasts),
        total_episodes=count,
    )

    podcast_episodes = []

    for podcast, episode_count in zip(
        podcasts,
        episode_counts,
    ):
        release_dates = generate_episode_release_dates(
            episode_count
        )

        for sequence_number, release_date in enumerate(
            release_dates,
            start=1,
        ):
            episode = generate_podcast_episode(
                podcast=podcast,
                episode_number=sequence_number,
                release_date=release_date,
            )

            podcast_episodes.append(episode)

    return podcast_episodes