"""
Generate synthetic session data for the Pulse Music Analytics source database.

This module generates application session transaction data that conforms
to the source.sessions table structure and maintains valid relationships
with the users table.

Session activity is generated primarily across the analytical period
(2023-2025).

Intentional data-quality anomalies such as future timestamps,
inconsistent device/OS representations, invalid countries, duplicate
sessions, and sessions with an end timestamp before the start timestamp
should be introduced separately during the raw/staging data-quality
process.
"""

import random
from datetime import datetime, timedelta

from . import config
from .utils import (
    generate_uuid,
    random_choice,
    random_timestamp,
    weighted_choice,
)


# ---------------------------------------------------------------------------
# Session-specific configuration
# ---------------------------------------------------------------------------

SESSION_END_MISSING_RATE = config.MISSING_VALUE_RATES[
    "session_end_timestamp"
]

DEVICE_TYPE_MISSING_RATE = 0.02
OPERATING_SYSTEM_MISSING_RATE = 0.02
COUNTRY_MISSING_RATE = 0.02

# Realistic session duration range.
MIN_SESSION_DURATION_SECONDS = 30
MAX_SESSION_DURATION_SECONDS = 14_400  # 4 hours


# ---------------------------------------------------------------------------
# Timestamp generation
# ---------------------------------------------------------------------------

def generate_session_start_timestamp() -> datetime:
    """
    Generate a session start timestamp within the analytical period.

    Returns:
        A UTC-naive session start datetime.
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


def generate_session_end_timestamp(
    session_start_timestamp: datetime,
) -> datetime | None:
    """
    Generate a session end timestamp.

    A small percentage of sessions have no recorded end timestamp,
    representing active sessions or sessions where the termination
    event was not captured.

    Args:
        session_start_timestamp: Session start datetime.

    Returns:
        A session end datetime or None.
    """

    if random.random() < SESSION_END_MISSING_RATE:
        return None

    session_duration = random.randint(
        MIN_SESSION_DURATION_SECONDS,
        MAX_SESSION_DURATION_SECONDS,
    )

    session_end_timestamp = (
        session_start_timestamp
        + timedelta(seconds=session_duration)
    )

    analytical_end = (
        datetime.fromisoformat(config.ANALYTICAL_END_DATE)
        + timedelta(days=1)
        - timedelta(seconds=1)
    )

    # Keep clean data within the analytical period.
    if session_end_timestamp > analytical_end:
        return analytical_end

    return session_end_timestamp


# ---------------------------------------------------------------------------
# Device and operating system generation
# ---------------------------------------------------------------------------

def generate_device_type() -> str | None:
    """
    Generate a session device type.

    Returns:
        A device type or None.
    """

    if random.random() < DEVICE_TYPE_MISSING_RATE:
        return None

    return weighted_choice(config.DEVICE_TYPE_WEIGHTS)


def generate_operating_system(
    device_type: str | None,
) -> str | None:
    """
    Generate an operating system compatible with the selected device.

    Args:
        device_type: Device type used during the session.

    Returns:
        An operating system or None.
    """

    if random.random() < OPERATING_SYSTEM_MISSING_RATE:
        return None

    if device_type is None:
        # If the device is unknown, choose from all supported
        # operating systems rather than creating a false relationship.
        operating_systems = [
            operating_system
            for systems in config.OPERATING_SYSTEMS.values()
            for operating_system in systems
        ]

        return random_choice(operating_systems)

    available_operating_systems = config.OPERATING_SYSTEMS.get(
        device_type,
        [],
    )

    if not available_operating_systems:
        return None

    return random_choice(available_operating_systems)


# ---------------------------------------------------------------------------
# Country generation
# ---------------------------------------------------------------------------

def generate_country(
    user: dict,
) -> str | None:
    """
    Generate the country associated with a session.

    The user's country is used when available so session geography
    remains consistent with the user dimension.

    Args:
        user: User record associated with the session.

    Returns:
        A country or None.
    """

    if random.random() < COUNTRY_MISSING_RATE:
        return None

    user_country = user.get("country")

    if user_country:
        return user_country

    return random_choice(config.COUNTRIES)


# ---------------------------------------------------------------------------
# Session generation
# ---------------------------------------------------------------------------

def generate_session(
    users: list[dict],
) -> dict:
    """
    Generate a single session record.

    Args:
        users: Previously generated user records.

    Returns:
        A dictionary representing one session.
    """

    if not users:
        raise ValueError(
            "users cannot be empty when generating sessions"
        )

    user = random_choice(users)

    session_start_timestamp = generate_session_start_timestamp()
    session_end_timestamp = generate_session_end_timestamp(
        session_start_timestamp
    )

    device_type = generate_device_type()
    operating_system = generate_operating_system(device_type)
    country = generate_country(user)

    return {
        "session_id": generate_uuid(),
        "session_start_timestamp": session_start_timestamp,
        "session_end_timestamp": session_end_timestamp,
        "device_type": device_type,
        "operating_system": operating_system,
        "country": country,
        "user_id": user["user_id"],
        "created_at": session_start_timestamp,
    }


# ---------------------------------------------------------------------------
# Session generation
# ---------------------------------------------------------------------------

def generate_sessions(
    users: list[dict],
    count: int | None = None,
) -> list[dict]:
    """
    Generate synthetic session records.

    Args:
        users: Previously generated user records.
        count: Number of sessions to generate. If None, the configured
            row count is used.

    Returns:
        A list of session dictionaries.
    """

    if count is None:
        count = config.FIXED_ROW_COUNTS["sessions"]

    if count < 0:
        raise ValueError("count cannot be negative")

    if not users:
        raise ValueError(
            "users cannot be empty when generating sessions"
        )

    sessions = []

    for _ in range(count):
        sessions.append(
            generate_session(users)
        )

    return sessions