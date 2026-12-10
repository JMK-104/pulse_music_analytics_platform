"""
Utility functions for Pulse Music Analytics source data generation.

This module contains reusable helpers for UUID generation, dates,
timestamps, weighted selections, nullable values, and numeric values.
Table-specific generation logic belongs in the individual generator
modules.
"""

import random
import csv
from pathlib import Path
import uuid
from datetime import date, datetime, timedelta
from decimal import Decimal


# =============================================================================
# RANDOM NUMBER GENERATION
# =============================================================================

def random_integer(min_value: int, max_value: int) -> int:
    """
    Generate a random integer between min_value and max_value, inclusive.
    """
    return random.randint(min_value, max_value)


def random_float(min_value: float, max_value: float) -> float:
    """
    Generate a random floating-point number between min_value and max_value.
    """
    return random.uniform(min_value, max_value)


def random_decimal(
    min_value: float,
    max_value: float,
    decimal_places: int = 2
) -> Decimal:
    """
    Generate a random Decimal value within the specified range.
    """
    value = random.uniform(min_value, max_value)

    return Decimal(str(round(value, decimal_places)))


def probability_event(probability: float) -> bool:
    """
    Return True with the specified probability.

    probability must be between 0.0 and 1.0.
    """
    if not 0.0 <= probability <= 1.0:
        raise ValueError("probability must be between 0.0 and 1.0")

    return random.random() < probability


# =============================================================================
# UUID GENERATION
# =============================================================================

def generate_uuid() -> uuid.UUID:
    """
    Generate a random UUID4.
    """
    return uuid.uuid4()


# =============================================================================
# DATE GENERATION
# =============================================================================

def random_date(
    start_date: date,
    end_date: date
) -> date:
    """
    Generate a random date between start_date and end_date, inclusive.
    """
    if start_date > end_date:
        raise ValueError("start_date cannot be after end_date")

    days_between = (end_date - start_date).days

    return start_date + timedelta(
        days=random.randint(0, days_between)
    )


def random_date_after(
    start_date: date,
    end_date: date
) -> date:
    """
    Generate a random date strictly after start_date and on or before
    end_date.
    """
    if start_date >= end_date:
        raise ValueError("start_date must be before end_date")

    days_between = (end_date - start_date).days

    return start_date + timedelta(
        days=random.randint(1, days_between)
    )


# =============================================================================
# TIMESTAMP GENERATION
# =============================================================================

def random_timestamp(
    start_datetime: datetime,
    end_datetime: datetime
) -> datetime:
    """
    Generate a random timestamp between start_datetime and end_datetime,
    inclusive.
    """
    if start_datetime > end_datetime:
        raise ValueError(
            "start_datetime cannot be after end_datetime"
        )

    total_seconds = int(
        (end_datetime - start_datetime).total_seconds()
    )

    random_seconds = random.randint(0, total_seconds)

    return start_datetime + timedelta(
        seconds=random_seconds
    )


def date_to_datetime(value: date) -> datetime:
    """
    Convert a date to a datetime at midnight.
    """
    return datetime.combine(value, datetime.min.time())


# =============================================================================
# WEIGHTED SELECTION
# =============================================================================

def weighted_choice(weights: dict) -> str:
    """
    Select one value from a dictionary according to its weights.

    Example:

        weighted_choice({
            "Mobile": 0.60,
            "Desktop": 0.40
        })
    """
    if not weights:
        raise ValueError("weights dictionary cannot be empty")

    values = list(weights.keys())
    probabilities = list(weights.values())

    if any(weight < 0 for weight in probabilities):
        raise ValueError("weights cannot contain negative values")

    total = sum(probabilities)

    if total <= 0:
        raise ValueError("sum of weights must be greater than zero")

    normalized_weights = [
        weight / total
        for weight in probabilities
    ]

    return random.choices(
        values,
        weights=normalized_weights,
        k=1
    )[0]


def random_choice(values: list):
    """
    Select one item randomly from a list.
    """
    if not values:
        raise ValueError("values list cannot be empty")

    return random.choice(values)


# =============================================================================
# NULLABLE VALUES
# =============================================================================

def nullable_value(
    value,
    null_probability: float
):
    """
    Return None according to null_probability; otherwise return value.
    """
    if probability_event(null_probability):
        return None

    return value


def random_nullable_choice(
    values: list,
    null_probability: float
):
    """
    Randomly select an item from values or return None according to
    null_probability.
    """
    if probability_event(null_probability):
        return None

    return random_choice(values)


# =============================================================================
# NUMERIC DISTRIBUTIONS
# =============================================================================

def random_non_negative_integer(
    min_value: int,
    max_value: int
) -> int:
    """
    Generate a non-negative integer.
    """
    if min_value < 0:
        raise ValueError("min_value cannot be negative")

    if max_value < min_value:
        raise ValueError(
            "max_value cannot be less than min_value"
        )

    return random.randint(min_value, max_value)


def random_positive_integer(
    min_value: int,
    max_value: int
) -> int:
    """
    Generate a positive integer.
    """
    if min_value < 1:
        raise ValueError("min_value must be at least 1")

    if max_value < min_value:
        raise ValueError(
            "max_value cannot be less than min_value"
        )

    return random.randint(min_value, max_value)


# =============================================================================
# LIST / SEQUENCE HELPERS
# =============================================================================

def sample_unique(values: list, count: int) -> list:
    """
    Select count unique items from values.
    """
    if count < 0:
        raise ValueError("count cannot be negative")

    if count > len(values):
        raise ValueError(
            "count cannot exceed the number of available values"
        )

    return random.sample(values, count)


def shuffled(values: list) -> list:
    """
    Return a shuffled copy of values without modifying the original list.
    """
    result = values.copy()
    random.shuffle(result)

    return result

# =============================================================================
# CSV WRITER HELPER
# =============================================================================

def write_csv(
    records: list[dict],
    output_path: Path,
) -> None:
    """
    Write a list of dictionaries to a CSV file.
    """
    if not records:
        raise ValueError("records cannot be empty")

    output_path.parent.mkdir(
        parents=True,
        exist_ok=True,
    )

    fieldnames = list(records[0].keys())

    with output_path.open(
        "w",
        newline="",
        encoding="utf-8",
    ) as file:
        writer = csv.DictWriter(
            file,
            fieldnames=fieldnames,
        )

        writer.writeheader()
        writer.writerows(records)