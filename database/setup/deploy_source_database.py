from pathlib import Path
import subprocess

from data.source.generators.generate_source_data import generate_all


PROJECT_ROOT = Path(__file__).resolve().parents[2]

SQL_FILE = (
    PROJECT_ROOT
    / "database"
    / "setup"
    / "deploy_database.sql"
)


def deploy_source_database() -> None:
    """
    Generate source data and deploy the PostgreSQL source database.
    """

    print()
    print("=" * 70)
    print("PULSE MUSIC ANALYTICS")
    print("SOURCE DATABASE DEPLOYMENT")
    print("=" * 70)

    # -----------------------------------------------------------------------
    # 1. Generate source data
    # -----------------------------------------------------------------------

    print()
    print("Generating source data...")

    generate_all()

    # -----------------------------------------------------------------------
    # 2. Deploy PostgreSQL source database
    # -----------------------------------------------------------------------

    print()
    print("Deploying PostgreSQL source database...")

    subprocess.run(
        [
            "psql",
            "-d",
            "pulse_music",
            "-f",
            str(SQL_FILE),
        ],
        cwd=PROJECT_ROOT,
        check=True,
    )

    print()
    print("=" * 70)
    print("SOURCE DATABASE DEPLOYMENT COMPLETE")
    print("=" * 70)
    print()


if __name__ == "__main__":
    deploy_source_database()