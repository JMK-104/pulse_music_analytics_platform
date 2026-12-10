"""
User data generator for Pulse Music Analytics.

This module generates synthetic user records for the source.users table.
It is responsible only for generating user data; file output and database
loading are handled elsewhere.
"""

import random
from datetime import date, datetime, timedelta

from . import config
from .utils import (
    generate_uuid,
    random_choice,
    random_date,
    weighted_choice,
)


# =============================================================================
# NAME DATA
# =============================================================================

FIRST_NAMES = [
    # US/UK Names
    "James",
    "John",
    "Michael",
    "David",
    "Daniel",
    "Robert",
    "William",
    "Joseph",
    "Thomas",
    "Christopher",
    "Matthew",
    "Andrew",
    "Anthony",
    "Joshua",
    "Benjamin",
    "Samuel",
    "Alexander",
    "Emily",
    "Emma",
    "Olivia",
    "Sophia",
    "Isabella",
    "Mia",
    "Charlotte",
    "Amelia",
    "Harper",
    "Evelyn",
    "Grace",
    "Ella",
    "Ava",
    "Liam",
    "Noah",
    "Ethan",
    "Lucas",
    "Mason",
    "Logan",
    "Oliver",
    "Elijah",
    "Henry",
    "Sebastian",
    # Latin America, Spain & Italy
    "Mateo",
    "Gabriel",
    "Carlos",
    "Alejandro",
    "Marco",
    "Luca",
    "Valentina",
    "Lucia",
    "Camila",
    "Mateus",
    "Beatriz",
    "Giulia",
    "Francesca",
    # France, Germany & Netherlands
    "Pierre",
    "Jean",
    "Luc",
    "Chloe",
    "Marie",
    "Hans",
    "Stefan",
    "Greta",
    "Hannah",
    "Daan",
    "Sem",
    "Sophie",
    # Nordic (Sweden & Norway)
    "Elias",
    "Oscar",
    "Alice",
    "Emil",
    "Magnus",
    "Nora",
    # Africa (South Africa, Nigeria, Kenya, Uganda, Ghana)
    "Thabo",
    "Sipho",
    "Mandla",
    "Lerato",
    "Chidi",
    "Emeka",
    "Ngozi",
    "Adebayo",
    "Kiprop",
    "Baraka",
    "Wanjiru",
    "Kato",
    "Wasswa",
    "Nakato",
    "Kwame",
    "Kofi",
    "Ama",
    "Abena",
    # India
    "Aarav",
    "Vihaan",
    "Rohan",
    "Ananya",
    "Priya",
    "Aditi",
    # Japan
    "Kenji",
    "Hiroshi",
    "Yuki",
    "Sakura",
    "Hana",
    "Ren",
]


LAST_NAMES = [
    # US/UK Names
    "Smith",
    "Johnson",
    "Williams",
    "Brown",
    "Jones",
    "Garcia",
    "Miller",
    "Davis",
    "Wilson",
    "Anderson",
    "Thomas",
    "Taylor",
    "Moore",
    "Jackson",
    "Martin",
    "Lee",
    "Harris",
    "Clark",
    "Lewis",
    "Walker",
    "Hall",
    "Allen",
    "Young",
    "King",
    "Wright",
    "Scott",
    "Green",
    "Baker",
    "Adams",
    "Nelson",
    "Carter",
    "Mitchell",
    "Roberts",
    "Turner",
    "Phillips",
    "Campbell",
    "Parker",
    "Evans",
    "Edwards",
    # Latin America, Spain & Italy
    "Rodriguez",
    "Martinez",
    "Lopez",
    "Hernandez",
    "Silva",
    "Santos",
    "Oliveira",
    "Souza",
    "Rossi",
    "Russo",
    "Ferrari",
    "Esposito",
    # France, Germany & Netherlands
    "Dubois",
    "Moreau",
    "Schmidt",
    "Weber",
    "Wagner",
    "Becker",
    "De Jong",
    "Jansen",
    "De Vries",
    # Nordic (Sweden & Norway)
    "Andersson",
    "Johansson",
    "Karlsson",
    "Hansen",
    "Johansen",
    "Olsen",
    # Africa (South Africa, Nigeria, Kenya, Uganda, Ghana)
    "Dlamini",
    "Nkosi",
    "Khumalo",
    "Okafor",
    "Adeleke",
    "Omondi",
    "Kamau",
    "Mukasa",
    "Kigozi",
    "Namubiru",
    "Mensah",
    "Owusu",
    "Appiah",
    # India
    "Patel",
    "Kumar",
    "Sharma",
    "Gupta",
    "Joshi",
    "Verma",
    # Japan
    "Sato",
    "Suzuki",
    "Takahashi",
    "Tanaka",
    "Watanabe",
    "Ito",
]


# =============================================================================
# CITY DATA
# =============================================================================

CITIES_BY_COUNTRY = {
    "United States": [
        "New York",
        "Los Angeles",
        "Chicago",
        "Houston",
        "Seattle",
        "Atlanta",
    ],
    "United Kingdom": [
        "London",
        "Manchester",
        "Birmingham",
        "Liverpool",
        "Edinburgh",
    ],
    "Canada": [
        "Toronto",
        "Vancouver",
        "Montreal",
        "Calgary",
        "Ottawa",
    ],
    "Australia": [
        "Sydney",
        "Melbourne",
        "Brisbane",
        "Perth",
        "Adelaide",
    ],
    "Germany": [
        "Berlin",
        "Munich",
        "Hamburg",
        "Frankfurt",
        "Cologne",
    ],
    "France": [
        "Paris",
        "Lyon",
        "Marseille",
        "Toulouse",
        "Nice",
    ],
    "Brazil": [
        "Sao Paulo",
        "Rio de Janeiro",
        "Brasilia",
        "Salvador",
        "Fortaleza",
    ],
    "Mexico": [
        "Mexico City",
        "Guadalajara",
        "Monterrey",
        "Puebla",
        "Tijuana",
    ],
    "Spain": [
        "Madrid",
        "Barcelona",
        "Valencia",
        "Seville",
        "Malaga",
    ],
    "Italy": [
        "Rome",
        "Milan",
        "Naples",
        "Turin",
        "Florence",
    ],
    "Netherlands": [
        "Amsterdam",
        "Rotterdam",
        "The Hague",
        "Utrecht",
    ],
    "Sweden": [
        "Stockholm",
        "Gothenburg",
        "Malmo",
        "Uppsala",
    ],
    "Norway": [
        "Oslo",
        "Bergen",
        "Trondheim",
        "Stavanger",
    ],
    "South Africa": [
        "Johannesburg",
        "Cape Town",
        "Durban",
        "Pretoria",
    ],
    "Nigeria": [
        "Lagos",
        "Abuja",
        "Kano",
        "Ibadan",
        "Port Harcourt",
    ],
    "Kenya": [
        "Nairobi",
        "Mombasa",
        "Kisumu",
        "Nakuru",
    ],
    "Uganda": [
        "Kampala",
        "Entebbe",
        "Jinja",
        "Mbarara",
    ],
    "Ghana": [
        "Accra",
        "Kumasi",
        "Tamale",
        "Takoradi",
    ],
    "India": [
        "Mumbai",
        "Delhi",
        "Bangalore",
        "Hyderabad",
        "Chennai",
        "Kolkata",
    ],
    "Japan": [
        "Tokyo",
        "Osaka",
        "Kyoto",
        "Yokohama",
        "Nagoya",
    ],
}


# =============================================================================
# GENERATION SETTINGS
# =============================================================================

DATE_OF_BIRTH_MISSING_RATE = 0.03
GENDER_MISSING_RATE = 0.04
COUNTRY_MISSING_RATE = 0.02
CITY_MISSING_RATE = 0.05

MINIMUM_USER_AGE = 13
MAXIMUM_USER_AGE = 80


# =============================================================================
# HELPER FUNCTIONS
# =============================================================================

def generate_email(first_name: str, last_name: str, user_number: int) -> str:
    """
    Generate a unique email address for a user.
    """

    first = first_name.lower()
    last = last_name.lower()

    return f"{first}.{last}.{user_number}@example.com"


def generate_date_of_birth(registration_date: date) -> date | None:
    """
    Generate a realistic date of birth for a user.

    Users must be at least 13 years old on their registration date
    and no older than 80.
    """

    if random.random() < DATE_OF_BIRTH_MISSING_RATE:
        return None

    latest_birth_date = registration_date - timedelta(
        days=MINIMUM_USER_AGE * 365
    )

    earliest_birth_date = registration_date - timedelta(
        days=MAXIMUM_USER_AGE * 365
    )

    return random_date(
        earliest_birth_date,
        latest_birth_date,
    )


def generate_gender() -> str | None:
    """
    Generate a user's gender with a controlled missing-value rate.
    """

    if random.random() < GENDER_MISSING_RATE:
        return None

    return random_choice(config.GENDERS)


def generate_country() -> str | None:
    """
    Generate a user's country with a controlled missing-value rate.
    """

    if random.random() < COUNTRY_MISSING_RATE:
        return None

    return random_choice(config.COUNTRIES)


def generate_city(country: str | None) -> str | None:
    """
    Generate a city associated with the user's country.

    City may be NULL when the country is NULL or when the configured
    missing-value rate is triggered.
    """

    if country is None:
        return None

    if random.random() < CITY_MISSING_RATE:
        return None

    cities = CITIES_BY_COUNTRY.get(country)

    if not cities:
        return None

    return random_choice(cities)


def generate_registration_date() -> date:
    """
    Generate a user registration date between the first registration
    date and the end of the analytical observation period.
    """

    start_date = date.fromisoformat(
        config.FIRST_USER_REGISTRATION_DATE
    )

    end_date = date.fromisoformat(
        config.ANALYTICAL_END_DATE
    )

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

    total_seconds = int(
        (end_datetime - base_datetime).total_seconds()
    )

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

    for user_number in range(1, count + 1):

        first_name = random_choice(FIRST_NAMES)
        last_name = random_choice(LAST_NAMES)

        registration_date = generate_registration_date()

        user_id = generate_uuid()

        email = generate_email(
            first_name,
            last_name,
            user_number,
        )

        country = generate_country()
        city = generate_city(country)

        created_at = generate_timestamp(registration_date)

        updated_at = created_at

        user = {
            "user_id": user_id,
            "first_name": first_name,
            "last_name": last_name,
            "email": email,
            "date_of_birth": generate_date_of_birth(
                registration_date
            ),
            "gender": generate_gender(),
            "country": country,
            "city": city,
            "registration_date": registration_date,
            "is_active": generate_is_active(),
            "created_at": created_at,
            "updated_at": updated_at,
        }

        users.append(user)

    return users