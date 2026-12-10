"""
Orchestrate generation of all Pulse Music Analytics source datasets.

Responsibilities:
    - Seed the random number generator for reproducibility.
    - Generate datasets in dependency order.
    - Pass parent datasets to dependent generators.
    - Write each dataset to data/source/raw/.
    - Validate generated row counts.
    - Report progress, elapsed time, and row counts.
    - Fail fast if a generation step fails.
"""

import random
import time
from pathlib import Path

from . import users as users_generator
from . import artists as artists_generator
from . import albums as albums_generator
from . import songs as songs_generator
from . import playlists as playlists_generator
from . import podcasts as podcasts_generator
from . import podcast_episodes as podcast_episodes_generator
from . import sessions as sessions_generator
from . import listening_history as listening_history_generator
from . import podcast_listening_history as podcast_listening_history_generator
from . import user_subscriptions as user_subscriptions_generator
from . import payments as payments_generator
from . import marketing_campaigns as marketing_campaigns_generator
from . import campaign_performance as campaign_performance_generator
from . import exchange_rates as exchange_rates_generator

from .config import RANDOM_SEED, FIXED_ROW_COUNTS
from .utils import write_csv

BASE_DIR = Path(__file__).resolve().parent
RAW_DATA_DIR = BASE_DIR.parent / "raw"

TOTAL_STEPS = 16


# ---------------------------------------------------------------------------
# Helper functions
# ---------------------------------------------------------------------------


def validate_row_count(
    dataset_name: str,
    records: list[dict],
) -> None:
    """
    Validate the generated row count against the configured target.

    Raises:
        ValueError: If the generated row count does not match the target.
    """
    if dataset_name not in FIXED_ROW_COUNTS:
        return

    expected_count = FIXED_ROW_COUNTS[dataset_name]

    if len(records) != expected_count:
        raise ValueError(
            f"{dataset_name}: expected {expected_count:,} rows, "
            f"but generated {len(records):,} rows."
        )


def save_dataset(
    dataset_name: str,
    records: list[dict],
) -> None:
    """
    Write a generated dataset to the raw source-data directory.
    """
    output_path = RAW_DATA_DIR / f"{dataset_name}.csv"

    write_csv(
        records=records,
        output_path=output_path,
    )


def run_step(
    step_number: int,
    dataset_name: str,
    generator_function,
    *args,
    **kwargs,
) -> list[dict]:
    """
    Run one generator, validate the result, save it, and report progress.
    """
    print()
    print("=" * 70)
    print(f"Step {step_number}/{TOTAL_STEPS}: " f"Generating {dataset_name}")
    print("=" * 70)

    start_time = time.perf_counter()

    try:
        records = generator_function(
            *args,
            **kwargs,
        )

        if not isinstance(records, list):
            raise TypeError(
                f"{dataset_name}: generator must return a list of dictionaries."
            )

        if records:
            if not all(isinstance(record, dict) for record in records):
                raise TypeError(
                    f"{dataset_name}: every generated record must be a dictionary."
                )
        else:
            raise ValueError(f"{dataset_name}: generator returned an empty dataset.")

        validate_row_count(
            dataset_name=dataset_name,
            records=records,
        )

        save_dataset(
            dataset_name=dataset_name,
            records=records,
        )

    except Exception as error:
        elapsed_time = time.perf_counter() - start_time

        print()
        print(f"FAILED: {dataset_name} " f"after {elapsed_time:.2f} seconds.")
        print(f"Error: {error}")

        raise

    elapsed_time = time.perf_counter() - start_time

    print(
        f"Completed: {dataset_name} | "
        f"{len(records):,} rows | "
        f"{elapsed_time:.2f} seconds"
    )

    return records


# ---------------------------------------------------------------------------
# Main orchestration
# ---------------------------------------------------------------------------


def generate_all() -> None:
    """
    Generate all Pulse Music Analytics source datasets.

    Datasets are generated in dependency order so that child tables
    receive valid IDs from their parent datasets.
    """

    print()
    print("#" * 70)
    print("PULSE MUSIC ANALYTICS")
    print("SOURCE DATA GENERATION")
    print("#" * 70)

    print()
    print(f"Random seed: {RANDOM_SEED}")
    print(f"Output directory: {RAW_DATA_DIR}")

    # -----------------------------------------------------------------------
    # Reproducibility
    # -----------------------------------------------------------------------

    random.seed(RANDOM_SEED)

    # -----------------------------------------------------------------------
    # Ensure output directory exists
    # -----------------------------------------------------------------------

    RAW_DATA_DIR.mkdir(
        parents=True,
        exist_ok=True,
    )

    overall_start_time = time.perf_counter()

    # -----------------------------------------------------------------------
    # 1. Users
    # -----------------------------------------------------------------------

    users = run_step(
        1,
        "users",
        users_generator.generate_users,
    )

    # -----------------------------------------------------------------------
    # 2. Artists
    # -----------------------------------------------------------------------

    artists = run_step(
        2,
        "artists",
        artists_generator.generate_artists,
    )

    # -----------------------------------------------------------------------
    # 3. Albums
    # -----------------------------------------------------------------------

    albums = run_step(
        3,
        "albums",
        albums_generator.generate_albums,
        artists=artists,
    )

    # -----------------------------------------------------------------------
    # 4. Songs
    # -----------------------------------------------------------------------

    songs = run_step(
        4,
        "songs",
        songs_generator.generate_songs,
        artists=artists,
        albums=albums,
    )

    # -----------------------------------------------------------------------
    # 5. Playlists
    # -----------------------------------------------------------------------

    playlists = run_step(
        5,
        "playlists",
        playlists_generator.generate_playlists,
        users=users,
    )

    # -----------------------------------------------------------------------
    # 6. Podcasts
    # -----------------------------------------------------------------------

    podcasts = run_step(
        6,
        "podcasts",
        podcasts_generator.generate_podcasts,
    )

    # -----------------------------------------------------------------------
    # 7. Podcast episodes
    # -----------------------------------------------------------------------

    podcast_episodes = run_step(
        7,
        "podcast_episodes",
        podcast_episodes_generator.generate_podcast_episodes,
        podcasts=podcasts,
    )

    # -----------------------------------------------------------------------
    # 8. Sessions
    # -----------------------------------------------------------------------

    sessions = run_step(
        8,
        "sessions",
        sessions_generator.generate_sessions,
        users=users,
    )

    # -----------------------------------------------------------------------
    # 9. Music listening history
    # -----------------------------------------------------------------------

    listening_history = run_step(
        9,
        "listening_history",
        listening_history_generator.generate_listening_history,
        users=users,
        songs=songs,
        playlists=playlists,
    )

    # -----------------------------------------------------------------------
    # 10. Podcast listening history
    # -----------------------------------------------------------------------

    podcast_listening_history = run_step(
        10,
        "podcast_listening_history",
        podcast_listening_history_generator.generate_podcast_listening_history,
        users=users,
        podcast_episodes=podcast_episodes,
    )

    # -----------------------------------------------------------------------
    # 11. User subscriptions
    # -----------------------------------------------------------------------

    user_subscriptions = run_step(
        11,
        "user_subscriptions",
        user_subscriptions_generator.generate,
        users=users,
    )

    # -----------------------------------------------------------------------
    # 12. Payments
    # -----------------------------------------------------------------------

    payments = run_step(
        12,
        "payments",
        payments_generator.generate,
        subscriptions=user_subscriptions,
        users=users,
    )

    # -----------------------------------------------------------------------
    # 13. Marketing campaigns
    # -----------------------------------------------------------------------

    marketing_campaigns = run_step(
        13,
        "marketing_campaigns",
        marketing_campaigns_generator.generate_marketing_campaigns,
    )

    # -----------------------------------------------------------------------
    # 14. Exchange rates
    # -----------------------------------------------------------------------

    exchange_rates = run_step(
        14,
        "exchange_rates",
        exchange_rates_generator.generate_exchange_rates,
    )

    # -----------------------------------------------------------------------
    # 15. Localize payment amounts
    # -----------------------------------------------------------------------

    payments = run_step(
        15,
        "payments",
        payments_generator.localize_payment_amounts,
        payments=payments,
        exchange_rates=exchange_rates,
    )

    # -----------------------------------------------------------------------
    # 16. Campaign performance
    # -----------------------------------------------------------------------

    campaign_performance = run_step(
        16,
        "campaign_performance",
        campaign_performance_generator.generate_campaign_performance,
        campaigns=marketing_campaigns,
    )

    # -----------------------------------------------------------------------
    # Completion summary
    # -----------------------------------------------------------------------

    total_elapsed_time = time.perf_counter() - overall_start_time

    print()
    print("#" * 70)
    print("SOURCE DATA GENERATION COMPLETE")
    print("#" * 70)

    print()
    print(f"Datasets generated: {TOTAL_STEPS}")
    print(f"Output directory: {RAW_DATA_DIR}")
    print(f"Total elapsed time: {total_elapsed_time:.2f} seconds")
    print()


# ---------------------------------------------------------------------------
# Script entry point
# ---------------------------------------------------------------------------

if __name__ == "__main__":
    generate_all()
