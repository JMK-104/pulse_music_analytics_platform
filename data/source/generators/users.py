import random
import numpy as np
from datetime import date, datetime, timedelta

from . import config
from .data_structures import user_data
from .utils import generate_uuid, random_date

# =============================================================================
# CONFIG IMPORTS
# =============================================================================

# Name Data
first_name_catalog = user_data.FIRST_NAMES
last_name_catalog = user_data.LAST_NAMES

# City Data
user_location = user_data.LOCATIONS

# Gender Data
user_gender = user_data.GENDERS

# =============================================================================
# GENERATION SETTINGS
# =============================================================================

# Random Number Generator
rng = np.random.default_rng(config.RANDOM_SEED)

# Missing Rates
DATE_OF_BIRTH_MISSING_RATE = 0.03
GENDER_MISSING_RATE = 0.04
COUNTRY_MISSING_RATE = 0.02
CITY_MISSING_RATE = 0.05

# Age Range
MINIMUM_USER_AGE = 13
MAXIMUM_USER_AGE = 80

# Generate the array of all possible ages (13 to 80 inclusive)
ages = np.arange(MINIMUM_USER_AGE, MAXIMUM_USER_AGE + 1)

# Construct a realistic weight curve for music streaming:
#    - Peak engagement around age 20-22
#    - Gradual decline through the 30s and 40s
#    - Steeper taper for older demographics (50+)
peak_age = 21
weights = np.exp(-0.05 * np.abs(ages - peak_age))

# Adjust weights to better fit streaming demographics
weights[ages < 18] *= 0.85  # Teens are high, but young adults are peak
weights[ages > 50] *= 0.40  # Steeper drop-off for older adults

# Normalize probabilities so they sum exactly to 1.0,
#    stored as a sequential list (youngest to oldest)
AGE_PROBABILITIES = (weights / np.sum(weights)).tolist()

# =============================================================================
# HELPER FUNCTIONS
# =============================================================================


def is_missing(rng: np.random.Generator, missing_rate: float) -> bool:
    return rng.random() < missing_rate


def generate_email(first_name: str, last_name: str, user_number: int) -> str:
    """
    Generate a unique email address for a user.
    """

    providers = ["gmail", "outlook", "hotmail", "yahoo"]
    provider_weights = [75, 20, 3, 2]
    provider_probabilities = np.array(provider_weights) / np.sum(provider_weights)

    first = first_name.lower()
    last = last_name.lower()
    provider = np.random.choice(providers, p=provider_probabilities)

    return f"{first}.{last}.{user_number}@{provider}.com"


def generate_date_of_birth(registration_date: date) -> date | None:
    """
    Generate a realistic date of birth for a user.

    Users must be at least 13 years old on their registration date
    and no older than 80, distributed realistically according to streaming trends.
    """
    if random.random() < DATE_OF_BIRTH_MISSING_RATE:
        return None

    # Sample a specific age (in years) based on our probability distribution
    chosen_age = int(np.random.choice(ages, p=AGE_PROBABILITIES))

    # Calculate the date range for that specific age year relative to registration
    latest_birth_date = registration_date - timedelta(days=chosen_age * 365)
    earliest_birth_date = registration_date - timedelta(days=(chosen_age + 1) * 365)

    # Return a random date within that specific year of age
    return random_date(earliest_birth_date, latest_birth_date)


def generate_registration_date() -> date:
    """
    Generate a user registration date between the first registration
    date and the end of the analytical observation period.
    """

    start_date = date.fromisoformat(config.FIRST_USER_REGISTRATION_DATE)

    end_date = date.fromisoformat(config.ANALYTICAL_END_DATE)

    return random_date(start_date, end_date)


def generate_is_active() -> bool:
    """
    Generate the user's active status using the configured active rate.
    """

    return random.random() < config.ACTIVE_RATES["users"]


def generate_timestamp(base_date: date) -> datetime:
    """
    Generate an audit timestamp associated with a user record.
    """

    base_datetime = datetime.combine(
        base_date,
        datetime.min.time(),
    )

    end_datetime = base_datetime + timedelta(
        hours=23,
        minutes=59,
        seconds=59,
    )

    total_seconds = int((end_datetime - base_datetime).total_seconds())

    random_seconds = random.randint(0, total_seconds)

    return base_datetime + timedelta(seconds=random_seconds)


# =============================================================================
# USER GENERATOR
# =============================================================================


def generate_users(count: int | None = None) -> list[dict]:
    """
    Generate synthetic user records.

    Parameters
    ----------
    count:
        Number of users to generate. If omitted, the value defined in
        config.FIXED_ROW_COUNTS["users"] is used.

    Returns
    -------
    list[dict]
        Generated user records.
    """

    if count is None:
        count = config.FIXED_ROW_COUNTS["users"]

    users = []
    region_probabilities = [0.3, 0.2, 0.2, 0.05, 0.1, 0.05, 0.05, 0.05]
    genders_f = [0.96, 0.03, 0.005, 0.005]
    genders_m = [0.03, 0.96, 0.005, 0.005]

    for user_number in range(1, count + 1):

        # Select region and subgroup keys
        region_key = rng.choice(list(first_name_catalog.keys()), p=region_probabilities)

        subgroup_key = rng.choice(list(first_name_catalog[region_key].keys()))

        gender_key = rng.choice(
            list(first_name_catalog[region_key][subgroup_key].keys())
        )

        # Select values from the existing dictionaries
        first_name = rng.choice(
            first_name_catalog[region_key][subgroup_key][gender_key]
        )

        last_name = rng.choice(last_name_catalog[region_key][subgroup_key])

        country = rng.choice(list(user_location[region_key][subgroup_key].keys()))

        city = rng.choice(user_location[region_key][subgroup_key][country])

        # Generate the recorded gender
        if gender_key == "female":
            gender = rng.choice(user_gender, p=genders_f)
        else:
            gender = rng.choice(user_gender, p=genders_m)

        # Apply missingness independently
        if is_missing(rng, GENDER_MISSING_RATE):
            gender = None

        if is_missing(rng, COUNTRY_MISSING_RATE):
            country = None

        if is_missing(rng, CITY_MISSING_RATE):
            city = None
        registration_date = generate_registration_date()

        user_id = generate_uuid()

        email = generate_email(
            first_name,
            last_name,
            user_number,
        )

        created_at = generate_timestamp(registration_date)

        updated_at = created_at

        user = {
            "user_id": user_id,
            "first_name": first_name,
            "last_name": last_name,
            "email": email,
            "date_of_birth": generate_date_of_birth(registration_date),
            "gender": gender,
            "country": country,
            "city": city,
            "registration_date": registration_date,
            "is_active": generate_is_active(),
            "created_at": created_at,
            "updated_at": updated_at,
        }

        users.append(user)

    return users
