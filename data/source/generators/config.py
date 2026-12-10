"""
Configuration for Pulse Music Analytics source data generation.

This module contains dataset-wide settings, row counts, controlled
vocabularies, and probability distributions used by the source-data
generators.
"""

# =============================================================================
# DATASET SETTINGS
# =============================================================================

RANDOM_SEED = 42

# Platform history
PLATFORM_LAUNCH_DATE = "2015-01-25"
FIRST_USER_REGISTRATION_DATE = "2015-02-01"
CATALOG_START_DATE = "1960-01-01"

# Analytical observation period
ANALYTICAL_START_DATE = "2023-01-01"
ANALYTICAL_END_DATE = "2025-12-31"

ANALYTICAL_YEARS = [2023, 2024, 2025]


# =============================================================================
# ROW COUNTS
# =============================================================================

FIXED_ROW_COUNTS = {
    "users": 2_000,
    "artists": 500,
    "albums": 1_500,
    "songs": 10_000,
    "playlists": 3_000,
    "podcasts": 250,
    "podcast_episodes": 2_500,
    "sessions": 40_000,
    "listening_history": 400_000,
    "podcast_listening_history": 60_000,
    "user_subscriptions": 5_000,
    "marketing_campaigns": 150,
}


# =============================================================================
# GENERAL CONTROLLED VALUES
# =============================================================================


COUNTRIES = [
    # North America
    "United States",
    "Canada",
    # Europe
    "Spain",
    "Portugal",
    "France",
    "Belgium",
    "Switzerland",
    "Germany",
    "Austria",
    "Italy",
    "Sweden",
    "Norway",
    "Netherlands",
    # British Isles
    "England",
    "Scotland",
    "Wales",
    "Northern Ireland",
    "Republic of Ireland",
    # Australia and New Zealand
    "Australia",
    "New Zealand",
    # Latin America
    "Mexico",
    "Brazil",
    "Argentina",
    "Colombia",
    "Peru",
    "Chile",
    # Africa
    "South Africa",
    "Nigeria",
    "Kenya",
    "Uganda",
    "Ghana",
    # South Asia
    "India",
    "Pakistan",
    "Bangladesh",
    "Sri Lanka",
    # East Asia
    "Japan",
    "China",
    "South Korea",
]

LANGUAGES = [
    "English",
    "Spanish",
    "French",
    "German",
    "Portuguese",
    "Italian",
    "Japanese",
    "Korean",
    "Swahili",
    "Hindi",
]

GENRES = [
    "Pop",
    "Hip-Hop",
    "Rock",
    "R&B",
    "Electronic",
    "Country",
    "Jazz",
    "Classical",
    "Reggae",
    "Latin",
    "Afrobeats",
    "Alternative",
    "Metal",
]

corrected_genres = {
    "Pop": "pop",
    "Hip-Hop": "hip_hop",
    "Rock": "rock",
    "R&B": "r_and_b",
    "Electronic": "electronic",
    "Country": "country",
    "Jazz": "jazz",
    "Classical": "classical",
    "Reggae": "reggae",
    "Latin": "latin",
    "Afrobeats": "afrobeats",
    "Alternative": "alternative",
    "Metal": "metal",
}

# =============================================================================
# DEVICE / PLATFORM SETTINGS
# =============================================================================

DEVICE_TYPES = [
    "Mobile",
    "Desktop",
    "Tablet",
    "Smart TV",
    "Web",
]


OPERATING_SYSTEMS = {
    "Mobile": [
        "Android",
        "iOS",
    ],
    "Desktop": [
        "Windows",
        "macOS",
        "Linux",
    ],
    "Tablet": [
        "Android",
        "iPadOS",
    ],
    "Smart TV": [
        "Android TV",
        "tvOS",
        "Tizen",
    ],
    "Web": [
        "Windows",
        "macOS",
        "Linux",
    ],
}


# =============================================================================
# PLAYLIST SETTINGS
# =============================================================================

PLAYLIST_TYPES = [
    "User",
    "Editorial",
    "Algorithmic",
]

PUBLIC_PLAYLIST_RATE = 0.65


# =============================================================================
# PODCAST SETTINGS
# =============================================================================

PODCAST_CATEGORIES = [
    "News",
    "Comedy",
    "Society & Culture",
    "Sports",
    "Business",
    "Technology",
    "True Crime",
    "Education",
    "Health",
    "Arts",
    "Music",
    "Science",
]


PODCAST_SOURCE_TYPES = [
    "Search",
    "Podcast Page",
    "Library",
    "Recommendation",
    "Playlist",
    "Autoplay",
]


# =============================================================================
# MUSIC PLAYBACK SETTINGS
# =============================================================================

MUSIC_SOURCE_TYPES = [
    "Search",
    "Playlist",
    "Album",
    "Artist",
    "Library",
    "Recommendation",
    "Radio",
    "Autoplay",
]


# =============================================================================
# SUBSCRIPTION SETTINGS
# =============================================================================

SUBSCRIPTION_PLANS = [
    "Free",
    "Premium",
    "Family",
    "Student",
]


BILLING_CYCLES = [
    "Monthly",
    "Annual",
]


SUBSCRIPTION_STATUSES = [
    "Active",
    "Cancelled",
    "Expired",
    "Paused",
]


# =============================================================================
# PAYMENT SETTINGS
# =============================================================================

PAYMENT_METHODS = [
    "Card",
    "Mobile Money",
    "Bank Transfer",
    "Digital Wallet",
]


PAYMENT_STATUSES = [
    "Completed",
    "Failed",
    "Refunded",
    "Pending",
]


CURRENCIES = [
    "USD",
    "GBP",
    "EUR",
    "CAD",
    "AUD",
    "ZAR",
    "NGN",
    "KES",
    "UGX",
    "GHS",
]


# =============================================================================
# MARKETING SETTINGS
# =============================================================================

MARKETING_CHANNELS = [
    "Social Media",
    "Email",
    "Search",
    "Display",
    "Influencer",
    "Affiliate",
    "In-App",
]


CAMPAIGN_OBJECTIVES = [
    "Acquisition",
    "Retention",
    "Engagement",
    "Conversion",
    "Brand Awareness",
]


# =============================================================================
# DATA QUALITY SETTINGS
# =============================================================================

MISSING_VALUE_RATES = {
    "artist_country": 0.02,
    "artist_genre": 0.03,
    "album_label": 0.05,
    "song_genre": 0.03,
    "playlist_description": 0.20,
    "podcast_category": 0.03,
    "podcast_country": 0.05,
    "episode_number": 0.10,
    "session_end_timestamp": 0.05,
    "campaign_objective": 0.05,
    "campaign_metrics": 0.03,
}


# =============================================================================
# ACTIVITY / STATUS DISTRIBUTIONS
# =============================================================================

ACTIVE_RATES = {
    "users": 0.90,
    "artists": 0.85,
    "songs": 0.92,
    "podcasts": 0.90,
    "podcast_episodes": 0.93,
}


# =============================================================================
# PLAYLIST DISTRIBUTION
# =============================================================================

PLAYLIST_TYPE_WEIGHTS = {
    "User": 0.70,
    "Editorial": 0.15,
    "Algorithmic": 0.15,
}

PUBLIC_PLAYLIST_RATE = 0.65


# =============================================================================
# DEVICE DISTRIBUTION
# =============================================================================

DEVICE_TYPE_WEIGHTS = {
    "Mobile": 0.55,
    "Desktop": 0.20,
    "Tablet": 0.10,
    "Smart TV": 0.05,
    "Web": 0.10,
}


# =============================================================================
# SUBSCRIPTION DISTRIBUTION
# =============================================================================

SUBSCRIPTION_PLAN_WEIGHTS = {
    "Free": 0.35,
    "Premium": 0.40,
    "Family": 0.15,
    "Student": 0.10,
}


BILLING_CYCLE_WEIGHTS = {
    "Monthly": 0.75,
    "Annual": 0.25,
}


# =============================================================================
# PLAYBACK DISTRIBUTION
# =============================================================================

MUSIC_SOURCE_TYPE_WEIGHTS = {
    "Search": 0.15,
    "Playlist": 0.25,
    "Album": 0.10,
    "Artist": 0.05,
    "Library": 0.10,
    "Recommendation": 0.20,
    "Radio": 0.10,
    "Autoplay": 0.05,
}


PODCAST_SOURCE_TYPE_WEIGHTS = {
    "Search": 0.15,
    "Podcast Page": 0.25,
    "Library": 0.15,
    "Recommendation": 0.25,
    "Playlist": 0.05,
    "Autoplay": 0.15,
}


# =============================================================================
# CONTENT / BEHAVIOR SETTINGS
# =============================================================================

EXPLICIT_SONG_RATE = 0.15
EXPLICIT_EPISODE_RATE = 0.12

SKIPPED_PLAYBACK_RATE = 0.12

COMPLETION_THRESHOLD = 0.90


# =============================================================================
# CAMPAIGN SETTINGS
# =============================================================================

CAMPAIGN_SPEND_OVER_BUDGET_RATE = 0.02
