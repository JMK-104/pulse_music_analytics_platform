"""
Generate synthetic user subscription data for the Pulse Music Analytics
source database.

This module generates clean subscription lifecycle data that conforms
to the source.user_subscriptions table structure and maintains valid
relationships with the users table.

Each user may have multiple subscription records over time. Subscription
records are generated with realistic lifecycle states, plan changes,
cancellations, expirations, and renewals.

Intentional data-quality anomalies such as overlapping subscription
periods, duplicate records, invalid plans/statuses, future-dated events,
missing end dates for terminated subscriptions, and contradictory
status/auto-renew combinations should be introduced separately during
the raw/staging data-quality process.
"""

import random
from calendar import monthrange
from datetime import date, timedelta

from .config import (
    ANALYTICAL_END_DATE,
    FIRST_USER_REGISTRATION_DATE,
    FIXED_ROW_COUNTS,
)
from .utils import (
    generate_uuid,
    weighted_choice,
)


# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------

TARGET_SUBSCRIPTIONS = FIXED_ROW_COUNTS["user_subscriptions"]

SUBSCRIPTION_START_DATE = date.fromisoformat(FIRST_USER_REGISTRATION_DATE)
SUBSCRIPTION_END_DATE = date.fromisoformat(ANALYTICAL_END_DATE)


# ---------------------------------------------------------------------------
# Subscription Duration Configuration
# ---------------------------------------------------------------------------

# Monthly subscriptions normally last multiple billing cycles.
#
# These durations represent normal subscription behavior. When a
# subscription is constrained by the analytical observation period,
# its end date may be shortened so that the complete user history
# remains feasible.
MONTHLY_DURATION_RANGES = [
    (2, 3, 0.20),
    (4, 6, 0.30),
    (7, 12, 0.30),
    (13, 24, 0.20),
]


# Annual subscriptions normally last multiple years.
#
# As with monthly subscriptions, the generated period may be shortened
# when necessary to fit the user's requested history before the
# analytical cutoff.
ANNUAL_DURATION_RANGES = [
    (1, 1, 0.45),
    (2, 2, 0.35),
    (3, 3, 0.20),
]


# ---------------------------------------------------------------------------
# Initial Subscription Plan Distribution
# ---------------------------------------------------------------------------

# Most users enter the platform through the Free plan. A smaller
# percentage enter directly through a paid plan.
INITIAL_PLAN_WEIGHTS = {
    "Free": 0.85,
    "Premium": 0.07,
    "Student": 0.05,
    "Family": 0.03,
}


# ---------------------------------------------------------------------------
# Subscription History Configuration
# ---------------------------------------------------------------------------

# Maximum number of sequential subscription periods allowed
# for a single user.
MAX_SUBSCRIPTIONS_PER_USER = 6


# ---------------------------------------------------------------------------
# Billing Cycle Configuration
# ---------------------------------------------------------------------------

# Billing cycle distribution for paid plans.
PAID_BILLING_CYCLE_WEIGHTS = {
    "Monthly": 0.75,
    "Annual": 0.25,
}


# Free subscriptions do not technically have a billing cycle,
# but billing_cycle is NOT NULL in the source schema.
FREE_BILLING_CYCLE = "Monthly"


# ---------------------------------------------------------------------------
# Auto-Renew Configuration
# ---------------------------------------------------------------------------

# Probability that an active paid subscription has auto-renew enabled.
PAID_AUTO_RENEW_RATE = 0.75


# ---------------------------------------------------------------------------
# Rejoin Gap Configuration
# ---------------------------------------------------------------------------

# Probability of a gap between ended subscriptions.
#
# A gap represents a period in which the user is no longer subscribed
# before starting another subscription.
REJOIN_GAP_RATE = 0.60


# ---------------------------------------------------------------------------
# Subscription Plan Transitions
# ---------------------------------------------------------------------------

# Transition probabilities for the next subscription plan.
#
# These probabilities are conditional on the user's current plan.
NEXT_PLAN_WEIGHTS = {
    "Free": {
        "Premium": 0.55,
        "Student": 0.15,
        "Family": 0.10,
        "Free": 0.20,
    },
    "Premium": {
        "Premium": 0.50,
        "Family": 0.15,
        "Student": 0.05,
        "Free": 0.30,
    },
    "Family": {
        "Family": 0.50,
        "Premium": 0.25,
        "Student": 0.05,
        "Free": 0.20,
    },
    "Student": {
        "Student": 0.35,
        "Premium": 0.25,
        "Family": 0.05,
        "Free": 0.35,
    },
}


# ---------------------------------------------------------------------------
# Terminal Status Configuration
# ---------------------------------------------------------------------------

# Status distribution for subscriptions that end before
# the analytical observation period.
TERMINAL_STATUS_WEIGHTS = {
    "Cancelled": 0.50,
    "Expired": 0.45,
    "Paused": 0.05,
}


# ---------------------------------------------------------------------------
# Plan Helpers
# ---------------------------------------------------------------------------

def choose_initial_plan() -> str:
    """Choose the first subscription plan for a user."""
    return weighted_choice(INITIAL_PLAN_WEIGHTS)


def choose_next_plan(current_plan: str) -> str:
    """
    Choose the next subscription plan based on the user's
    current subscription plan.
    """
    if current_plan not in NEXT_PLAN_WEIGHTS:
        raise ValueError(
            f"Unknown subscription plan: {current_plan}"
        )

    return weighted_choice(
        NEXT_PLAN_WEIGHTS[current_plan]
    )


def choose_billing_cycle(plan_name: str) -> str:
    """
    Choose the billing cycle for a subscription.

    Free subscriptions use Monthly because billing_cycle is
    required by the source schema.
    """
    if plan_name == "Free":
        return FREE_BILLING_CYCLE

    return weighted_choice(
        PAID_BILLING_CYCLE_WEIGHTS
    )


# ---------------------------------------------------------------------------
# Date Helpers
# ---------------------------------------------------------------------------

def add_months(
    start_date: date,
    months: int,
) -> date:
    """
    Add a number of calendar months to a date.

    The day of the month is preserved where possible. If the target
    month does not contain that day, the date is adjusted to the final
    day of the target month.

    Examples:
        2023-01-15 + 1 month  -> 2023-02-15
        2023-01-31 + 1 month  -> 2023-02-28
        2024-01-31 + 1 month  -> 2024-02-29
    """
    if months < 0:
        raise ValueError(
            "months cannot be negative"
        )

    total_months = (
        start_date.year * 12
        + (start_date.month - 1)
        + months
    )

    target_year = total_months // 12
    target_month = (total_months % 12) + 1

    target_day = min(
        start_date.day,
        monthrange(
            target_year,
            target_month,
        )[1],
    )

    return date(
        target_year,
        target_month,
        target_day,
    )


def add_years(
    start_date: date,
    years: int,
) -> date:
    """
    Add a number of calendar years to a date.

    February 29 is adjusted to February 28 when the target year
    is not a leap year.
    """
    if years < 0:
        raise ValueError(
            "years cannot be negative"
        )

    target_year = start_date.year + years

    target_day = min(
        start_date.day,
        monthrange(
            target_year,
            start_date.month,
        )[1],
    )

    return date(
        target_year,
        start_date.month,
        target_day,
    )


def choose_monthly_duration_months() -> int:
    """
    Choose the normal duration of a monthly subscription in
    billing cycles.

    The ranges make shorter subscriptions more common while
    still allowing long-running subscriptions.
    """
    ranges = {
        (minimum, maximum): weight
        for minimum, maximum, weight in MONTHLY_DURATION_RANGES
    }

    selected_range = weighted_choice(ranges)

    minimum, maximum = selected_range

    return random.randint(
        minimum,
        maximum,
    )


def choose_annual_duration_years() -> int:
    """
    Choose the normal duration of an annual subscription
    in billing cycles.
    """
    ranges = {
        (minimum, maximum): weight
        for minimum, maximum, weight in ANNUAL_DURATION_RANGES
    }

    selected_range = weighted_choice(ranges)

    minimum, maximum = selected_range

    return random.randint(
        minimum,
        maximum,
    )


def generate_subscription_end_date(
    start_date: date,
    billing_cycle: str,
    latest_allowed_end_date: date | None = None,
) -> date:
    """
    Generate the natural end date for a subscription.

    Normal subscription durations are selected according to the
    configured monthly or annual duration distributions.

    If latest_allowed_end_date is supplied, the generated end date
    is capped at that date. This allows recently registered users
    and multi-period histories to remain temporally feasible.
    """
    if billing_cycle == "Monthly":

        duration_months = choose_monthly_duration_months()

        end_date = add_months(
            start_date=start_date,
            months=duration_months,
        )

    elif billing_cycle == "Annual":

        duration_years = choose_annual_duration_years()

        end_date = add_years(
            start_date=start_date,
            years=duration_years,
        )

    else:
        raise ValueError(
            f"Unknown billing cycle: {billing_cycle}"
        )

    end_date = min(
        end_date,
        SUBSCRIPTION_END_DATE,
    )

    if latest_allowed_end_date is not None:
        end_date = min(
            end_date,
            latest_allowed_end_date,
        )

    if end_date < start_date:
        raise RuntimeError(
            "Generated subscription end_date is before start_date."
        )

    return end_date


def generate_gap_after_subscription() -> int:
    """
    Generate the number of days between two subscription periods.

    Most gaps are relatively short, while a smaller proportion
    represent users returning after several months.
    """
    if random.random() < 0.75:
        return random.randint(
            1,
            30,
        )

    return random.randint(
        31,
        180,
    )


def generate_next_start_date(
    previous_end_date: date,
    remaining_subscriptions: int,
) -> date | None:
    """
    Generate the next subscription start date while ensuring that
    enough time remains for all requested subscription periods.

    Returns None only when there is genuinely no valid date remaining.
    """
    if remaining_subscriptions <= 0:
        return None

    latest_start_date = (
        SUBSCRIPTION_END_DATE
        - timedelta(
            days=(
                remaining_subscriptions
                * minimum_subscription_duration_days("Monthly")
                + (
                    remaining_subscriptions - 1
                )
                * minimum_gap_days()
            )
        )
    )

    if previous_end_date >= latest_start_date:
        return None

    maximum_gap = (
        latest_start_date - previous_end_date
    ).days

    if maximum_gap <= 0:
        return None

    if random.random() < REJOIN_GAP_RATE:
        preferred_gap = generate_gap_after_subscription()
    else:
        preferred_gap = 1

    gap_days = min(
        preferred_gap,
        maximum_gap,
    )

    next_start_date = (
        previous_end_date
        + timedelta(days=gap_days)
    )

    return next_start_date


# ---------------------------------------------------------------------------
# History Feasibility Helpers
# ---------------------------------------------------------------------------

def minimum_subscription_duration_days(
    billing_cycle: str,
) -> int:
    """
    Return the minimum number of calendar days allowed for a
    subscription period when fitting a requested history.

    The normal duration distributions are longer than this. This
    minimum is used only when determining whether a history can
    theoretically fit before the analytical cutoff.
    """
    if billing_cycle == "Monthly":
        return 0
    if billing_cycle == "Annual":
        return 0
    raise ValueError(f"Unknown billing cycle: {billing_cycle}")


def minimum_gap_days() -> int:
    """
    Return the minimum possible gap between subscription periods.
    """
    return 1


def can_fit_remaining_history(
    start_date: date,
    remaining_subscriptions: int,
) -> bool:
    """
    Determine whether the requested number of remaining subscription
    periods can theoretically fit between start_date and the
    analytical end date.

    A subscription period may be shortened to a zero-day period when
    necessary. A one-day gap is required between sequential subscription
    periods.
    """
    if remaining_subscriptions <= 0:
        return True

    available_days = (
        SUBSCRIPTION_END_DATE - start_date
    ).days

    minimum_period_days = minimum_subscription_duration_days(
        "Monthly"
    )

    minimum_gap = minimum_gap_days()

    required_days = (
        remaining_subscriptions * minimum_period_days
        + (remaining_subscriptions - 1) * minimum_gap
    )

    return available_days >= required_days


# ---------------------------------------------------------------------------
# Status Helpers
# ---------------------------------------------------------------------------

def choose_terminal_status() -> str:
    """Choose the terminal status of an ended subscription."""
    return weighted_choice(
        TERMINAL_STATUS_WEIGHTS
    )


def determine_subscription_status(
    end_date: date,
    is_final_record: bool,
) -> str:
    """
    Determine the status of a subscription.

    A final subscription that reaches the analytical cutoff is
    treated as Active. Its stored end_date will therefore be NULL.
    """
    if (
        is_final_record
        and end_date >= SUBSCRIPTION_END_DATE
    ):
        return "Active"

    return choose_terminal_status()


def determine_auto_renew(
    plan_name: str,
    subscription_status: str,
) -> bool:
    """
    Determine whether a subscription has auto-renew enabled.

    Free subscriptions never auto-renew.
    Cancelled, expired, and paused subscriptions do not auto-renew.
    Active paid subscriptions usually have auto-renew enabled.
    """
    if plan_name == "Free":
        return False

    if subscription_status in {
        "Cancelled",
        "Expired",
        "Paused",
    }:
        return False

    if subscription_status == "Active":
        return random.random() < PAID_AUTO_RENEW_RATE

    return False


# ---------------------------------------------------------------------------
# Subscription Record Generation
# ---------------------------------------------------------------------------

def generate_subscription_record(
    user_id,
    plan_name: str,
    start_date: date,
    is_final_record: bool,
    latest_allowed_end_date: date | None = None,
) -> dict:
    """
    Generate one clean subscription record.
    """
    billing_cycle = choose_billing_cycle(
        plan_name
    )

    end_date = generate_subscription_end_date(
        start_date=start_date,
        billing_cycle=billing_cycle,
        latest_allowed_end_date=latest_allowed_end_date,
    )

    status = determine_subscription_status(
        end_date=end_date,
        is_final_record=is_final_record,
    )

    stored_end_date = (
        None
        if status == "Active"
        else end_date
    )

    auto_renew = determine_auto_renew(
        plan_name=plan_name,
        subscription_status=status,
    )

    return {
        "subscription_id": generate_uuid(),
        "plan_name": plan_name,
        "billing_cycle": billing_cycle,
        "start_date": start_date,
        "end_date": stored_end_date,
        "user_id": user_id,
        "subscription_status": status,
        "auto_renew": auto_renew,
        "created_at": start_date,
        "updated_at": start_date,
    }


# ---------------------------------------------------------------------------
# User Subscription History
# ---------------------------------------------------------------------------

def generate_user_subscription_history(
    user_id,
    registration_date: date,
    history_length: int,
) -> list[dict]:
    """
    Generate a sequential subscription history for one user.

    Subscription periods:
    - begin no earlier than the user's registration date
    - never overlap
    - may contain gaps
    - may transition between plans
    - may end with one Active subscription

    Older users have more time available for multiple subscription
    periods, while recently registered users naturally have shorter
    periods when necessary.

    When the requested history is close to the analytical cutoff,
    subscription periods are shortened as necessary so that the
    requested number of records can still be generated.
    """
    if history_length < 1:
        raise ValueError(
            "history_length must be at least 1"
        )

    if history_length > MAX_SUBSCRIPTIONS_PER_USER:
        raise ValueError(
            "history_length cannot exceed "
            f"{MAX_SUBSCRIPTIONS_PER_USER}"
        )

    start_date = max(
        registration_date,
        SUBSCRIPTION_START_DATE,
    )

    available_history = determine_max_feasible_history_length(
        start_date=start_date,
        requested_length=history_length,
    )

    if available_history < history_length:
        raise RuntimeError(
            f"Unable to generate the requested subscription history "
            f"for user {user_id}: "
            f"requested={history_length}, "
            f"maximum_feasible={available_history}"
        )

    history = []

    current_plan = choose_initial_plan()

    for index in range(history_length):

        is_final_record = (
            index == history_length - 1
        )

        remaining_subscriptions = (
            history_length - index - 1
        )

        # Reserve enough time after the current subscription for all
        # remaining periods and their minimum gaps.
        #
        # Each remaining subscription may have zero days of duration when
        # necessary, while each transition requires at least one day.
        
        if remaining_subscriptions > 0:
            reserved_days = (
                remaining_subscriptions
                * minimum_subscription_duration_days("Monthly")
                + remaining_subscriptions
                * minimum_gap_days()
            )

            latest_allowed_end_date = (
                SUBSCRIPTION_END_DATE
                - timedelta(days=reserved_days)
            )

        else:
            latest_allowed_end_date = SUBSCRIPTION_END_DATE

        billing_cycle = choose_billing_cycle(
            current_plan
        )

        end_date = generate_subscription_end_date(
            start_date=start_date,
            billing_cycle=billing_cycle,
            latest_allowed_end_date=latest_allowed_end_date,
        )

        status = determine_subscription_status(
            end_date=end_date,
            is_final_record=is_final_record,
        )

        stored_end_date = (
            None
            if status == "Active"
            else end_date
        )

        auto_renew = determine_auto_renew(
            plan_name=current_plan,
            subscription_status=status,
        )

        record = {
            "subscription_id": generate_uuid(),
            "plan_name": current_plan,
            "billing_cycle": billing_cycle,
            "start_date": start_date,
            "end_date": stored_end_date,
            "user_id": user_id,
            "subscription_status": status,
            "auto_renew": auto_renew,
            "created_at": start_date,
            "updated_at": start_date,
        }

        history.append(record)

        # An Active subscription is the user's current subscription.
        # There cannot be another subscription after it.
        if status == "Active":
            break

        # If this was the final requested record, stop.
        if is_final_record:
            break

        remaining_subscriptions = (
            history_length - index - 1
        )

        next_start_date = generate_next_start_date(
            previous_end_date=end_date,
            remaining_subscriptions=remaining_subscriptions,
        )

        if next_start_date is None:
            raise RuntimeError(
                f"Subscription history became infeasible for user "
                f"{user_id} despite passing the feasibility check."
            )

        start_date = next_start_date

        current_plan = choose_next_plan(
            current_plan
        )

    if len(history) != history_length:
        raise RuntimeError(
            f"Generated subscription history length does not match "
            f"requested length for user {user_id}: "
            f"{len(history)} != {history_length}"
        )

    return history


def determine_max_feasible_history_length(
    start_date: date,
    requested_length: int,
) -> int:
    """
    Determine the maximum number of subscription periods that can
    theoretically fit between start_date and the analytical cutoff.

    The minimum valid model is:
        - zero days of subscription duration when necessary
        - one day between sequential subscriptions

    A zero-day subscription is only relevant for edge cases near
    the analytical cutoff. Sequential subscriptions still require
    a one-day gap.
    """
    if requested_length < 1:
        return 0

    if start_date > SUBSCRIPTION_END_DATE:
        return 0

    maximum_feasible = 0
    current_start = start_date

    for index in range(requested_length):

        minimum_duration = (
            minimum_subscription_duration_days(
                "Monthly"
            )
        )

        estimated_end = (
            current_start
            + timedelta(days=minimum_duration)
        )

        # The current subscription itself must fit.
        if estimated_end > SUBSCRIPTION_END_DATE:
            break

        maximum_feasible += 1

        # No gap is required after the final requested subscription.
        if index == requested_length - 1:
            break

        # A one-day gap is required before the next subscription.
        next_start = (
            estimated_end
            + timedelta(days=minimum_gap_days())
        )

        if next_start > SUBSCRIPTION_END_DATE:
            break

        current_start = next_start

    return maximum_feasible


# ---------------------------------------------------------------------------
# Subscription History Length Allocation
# ---------------------------------------------------------------------------

def calculate_history_length_weights(
    registration_date: date,
) -> dict:
    """
    Determine subscription-history length weights based on how long
    the user has been registered.

    Older users are more likely to have multiple subscription periods.
    Recent users are more likely to have one or two.
    """
    years_since_registration = (
        SUBSCRIPTION_END_DATE.year
        - registration_date.year
    )

    if years_since_registration <= 1:
        return {
            1: 0.75,
            2: 0.25,
        }

    if years_since_registration <= 3:
        return {
            1: 0.50,
            2: 0.35,
            3: 0.15,
        }

    if years_since_registration <= 6:
        return {
            1: 0.30,
            2: 0.35,
            3: 0.20,
            4: 0.10,
            5: 0.05,
        }

    return {
        1: 0.20,
        2: 0.25,
        3: 0.20,
        4: 0.15,
        5: 0.12,
        6: 0.08,
    }


def choose_history_length(
    registration_date: date,
) -> int:
    """
    Choose a realistic subscription-history length based on the
    user's registration date.
    """
    weights = calculate_history_length_weights(
        registration_date=registration_date
    )

    return int(
        weighted_choice(weights)
    )


# ---------------------------------------------------------------------------
# Subscription-Count Allocation
# ---------------------------------------------------------------------------

def allocate_subscription_counts(
    users: list[dict],
    target_count: int,
) -> dict:
    """
    Allocate exactly target_count subscription periods across users.

    Every user receives at least one subscription.

    Additional subscription periods are distributed according to
    registration-date-aware history preferences while respecting
    MAX_SUBSCRIPTIONS_PER_USER.
    """
    if not users:
        raise ValueError(
            "users cannot be empty"
        )

    if target_count < len(users):
        raise ValueError(
            "target_count cannot be smaller than "
            "the number of users"
        )

    user_counts = {}

    # First assign every user a realistic desired history length.
    for user in users:

        user_id = user["user_id"]
        registration_date = user["registration_date"]

        desired_length = choose_history_length(
            registration_date=registration_date
        )

        user_counts[user_id] = min(
            desired_length,
            MAX_SUBSCRIPTIONS_PER_USER,
        )

    current_count = sum(
        user_counts.values()
    )

    # If the initial distribution produces too many records,
    # reduce histories while preserving at least one subscription
    # per user.
    while current_count > target_count:

        eligible_users = [
            user_id
            for user_id, count in user_counts.items()
            if count > 1
        ]

        if not eligible_users:
            raise RuntimeError(
                "Unable to reduce subscription histories "
                "to the configured target."
            )

        user_id = random.choice(
            eligible_users
        )

        user_counts[user_id] -= 1
        current_count -= 1

    # If the initial distribution produces too few records,
    # add periods to eligible users until the exact target is reached.
    while current_count < target_count:

        eligible_users = [
            user
            for user in users
            if user_counts[user["user_id"]]
            < MAX_SUBSCRIPTIONS_PER_USER
        ]

        if not eligible_users:
            raise RuntimeError(
                "Unable to allocate enough subscription periods "
                "to reach the configured target."
            )

        user = random.choice(
            eligible_users
        )

        user_id = user["user_id"]

        user_counts[user_id] += 1
        current_count += 1

    return user_counts


# ---------------------------------------------------------------------------
# Validation
# ---------------------------------------------------------------------------

def validate_user_history(
    history: list[dict],
) -> None:
    """
    Validate one user's subscription history.

    Ensures:
    - records are chronological
    - sequential subscription periods have at least one day between them
    - active subscriptions are final
    - dates are valid
    - each non-active record has an end date
    """
    if not history:
        raise ValueError(
            "Subscription history cannot be empty"
        )

    previous_end_date = None

    for index, record in enumerate(history):

        start_date = record["start_date"]
        end_date = record["end_date"]
        status = record["subscription_status"]

        if end_date is not None and end_date < start_date:
            raise ValueError(
                "Subscription end_date cannot be before start_date"
            )

        if previous_end_date is not None:

            if start_date <= previous_end_date:
                raise ValueError(
                    "Subscription periods cannot overlap"
                )

        if status == "Active":

            if end_date is not None:
                raise ValueError(
                    "Active subscriptions must have NULL end_date"
                )

            if index != len(history) - 1:
                raise ValueError(
                    "Active subscription must be the final record"
                )

        if status != "Active" and end_date is None:
            raise ValueError(
                "Non-active subscriptions must have an end_date"
            )

        previous_end_date = end_date


# ---------------------------------------------------------------------------
# Public Generator
# ---------------------------------------------------------------------------

def generate(
    users: list[dict],
) -> list[dict]:
    """
    Generate the complete user subscription dataset.

    The resulting dataset targets exactly TARGET_SUBSCRIPTIONS
    subscription records.

    Subscription histories are generated independently for each user,
    with history length influenced by registration date.

    Recently registered users can receive shortened subscription
    periods when necessary to remain within the analytical observation
    period.
    """
    if not users:
        raise ValueError(
            "users cannot be empty"
        )

    if TARGET_SUBSCRIPTIONS < len(users):
        raise ValueError(
            "TARGET_SUBSCRIPTIONS cannot be smaller than "
            "the number of users"
        )

    subscription_counts = allocate_subscription_counts(
        users=users,
        target_count=TARGET_SUBSCRIPTIONS,
    )

    subscriptions = []

    for user in users:

        user_id = user["user_id"]
        registration_date = user["registration_date"]
        history_length = subscription_counts[user_id]

        history = generate_user_subscription_history(
            user_id=user_id,
            registration_date=registration_date,
            history_length=history_length,
        )

        validate_user_history(
            history
        )

        subscriptions.extend(
            history
        )

    # The generator should produce the configured target exactly.
    if len(subscriptions) != TARGET_SUBSCRIPTIONS:
        raise RuntimeError(
            "Generated subscription count does not match target: "
            f"{len(subscriptions)} != {TARGET_SUBSCRIPTIONS}"
        )

    return subscriptions