"""
Generate synthetic podcast listening history data for the Pulse Music
Analytics source database.

This module generates podcast episode playback transaction data that
conforms to the source.podcast_listening_history table structure and
maintains valid relationships with the users and podcast_episodes
tables.

Podcast listening follows a long-tail popularity distribution. A small
number of podcast episodes receive a disproportionate share of
listening activity, while most episodes receive relatively few plays.

Listening events are generated primarily across the analytical period
(2023-2025).

Intentional data-quality anomalies such as future timestamps, invalid
source values, duplicate playback events, excessive playback durations,
incorrect completion indicators, and orphaned identifiers should be
introduced separately during the raw/staging data-quality process.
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


DEVICE_TYPE_MISSING_RATE = 0.02
COMPLETION_THRESHOLD = config.COMPLETION_THRESHOLD

MIN_LISTENING_SECONDS = 5

# Controls how concentrated podcast listening is among popular episodes.
#
# Higher values create a stronger long-tail distribution.
EPISODE_POPULARITY_SHAPE = 1.35


def generate_playback_timestamp() -> datetime:
    """
    Generate a playback timestamp within the analytical period.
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


def generate_device_type() -> str | None:
    """
    Generate the device used for playback.
    """
    if random.random() < DEVICE_TYPE_MISSING_RATE:
        return None

    return weighted_choice(config.DEVICE_TYPE_WEIGHTS)


def generate_source_type() -> str:
    """
    Generate the source through which the podcast episode was played.
    """
    return weighted_choice(
        config.PODCAST_SOURCE_TYPE_WEIGHTS
    )


def generate_episode_popularity_weights(
    podcast_episodes: list[dict],
) -> dict:
    """
    Generate persistent popularity weights for podcast episodes.

    A Pareto distribution creates a realistic long-tail pattern where
    a relatively small number of episodes receive much more listening
    activity than the majority of episodes.

    Returns:
        Dictionary mapping episode_id to its popularity weight.
    """
    if not podcast_episodes:
        raise ValueError(
            "podcast_episodes cannot be empty when generating "
            "episode popularity weights"
        )

    weights = {}

    for episode in podcast_episodes:
        episode_id = episode["episode_id"]

        # Pareto distribution produces a heavy-tailed popularity curve.
        popularity_weight = random.paretovariate(
            EPISODE_POPULARITY_SHAPE
        )

        weights[episode_id] = popularity_weight

    return weights


def select_user(users: list[dict]) -> dict:
    """
    Randomly select a user for the listening event.
    """
    if not users:
        raise ValueError(
            "users cannot be empty when generating "
            "podcast listening history"
        )

    return random_choice(users)


def select_episode(
    podcast_episodes: list[dict],
    episode_popularity_weights: dict,
) -> dict:
    """
    Select a podcast episode using its persistent popularity weight.

    This prevents every episode from receiving an equal share of
    listening events.
    """
    if not podcast_episodes:
        raise ValueError(
            "podcast_episodes cannot be empty when generating "
            "podcast listening history"
        )

    episode_ids = [
        episode["episode_id"]
        for episode in podcast_episodes
    ]

    weights = [
        episode_popularity_weights[episode_id]
        for episode_id in episode_ids
    ]

    selected_episode_id = random.choices(
        episode_ids,
        weights=weights,
        k=1,
    )[0]

    # Build a lookup so the selected episode can be returned directly.
    episodes_by_id = {
        episode["episode_id"]: episode
        for episode in podcast_episodes
    }

    return episodes_by_id[selected_episode_id]


def generate_seconds_played(episode: dict) -> int:
    """
    Generate the number of seconds listened for an episode.

    Playback cannot exceed the actual episode duration.
    """
    episode_duration = episode["duration_seconds"]

    if episode_duration <= 0:
        raise ValueError(
            "episode duration must be greater than zero"
        )

    minimum_playback = min(
        MIN_LISTENING_SECONDS,
        episode_duration,
    )

    return random_integer(
        minimum_playback,
        episode_duration,
    )


def generate_completed(
    seconds_played: int,
    episode: dict,
) -> bool:
    """
    Determine whether the episode was completed.

    An episode is considered completed when at least the configured
    completion threshold was listened to.
    """
    episode_duration = episode["duration_seconds"]

    if episode_duration <= 0:
        return False

    listening_ratio = (
        seconds_played / episode_duration
    )

    return listening_ratio >= COMPLETION_THRESHOLD


def generate_podcast_listening_event(
    users: list[dict],
    episode: dict,
) -> dict:
    """
    Generate one podcast listening event.
    """
    user = select_user(users)

    playback_timestamp = generate_playback_timestamp()

    seconds_played = generate_seconds_played(
        episode
    )

    source_type = generate_source_type()

    device_type = generate_device_type()

    completed = generate_completed(
        seconds_played,
        episode,
    )

    return {
        "podcast_playback_id": generate_uuid(),
        "playback_timestamp": playback_timestamp,
        "seconds_played": seconds_played,
        "device_type": device_type,
        "source_type": source_type,
        "user_id": user["user_id"],
        "episode_id": episode["episode_id"],
        "completed": completed,
        "created_at": playback_timestamp,
    }


def generate_podcast_listening_history(
    users: list[dict],
    podcast_episodes: list[dict],
    count: int | None = None,
) -> list[dict]:
    """
    Generate podcast listening history using a long-tail episode
    popularity distribution.

    Each episode receives a persistent popularity weight before
    listening events are generated. This ensures that popular episodes
    consistently receive more plays throughout the dataset.
    """
    if count is None:
        count = config.FIXED_ROW_COUNTS[
            "podcast_listening_history"
        ]

    if count < 0:
        raise ValueError(
            "count cannot be negative"
        )

    if not users:
        raise ValueError(
            "users cannot be empty when generating "
            "podcast listening history"
        )

    if not podcast_episodes:
        raise ValueError(
            "podcast_episodes cannot be empty when generating "
            "podcast listening history"
        )

    episode_popularity_weights = (
        generate_episode_popularity_weights(
            podcast_episodes
        )
    )

    podcast_listening_history = []

    for _ in range(count):
        episode = select_episode(
            podcast_episodes,
            episode_popularity_weights,
        )

        event = generate_podcast_listening_event(
            users,
            episode,
        )

        podcast_listening_history.append(event)

    return podcast_listening_history