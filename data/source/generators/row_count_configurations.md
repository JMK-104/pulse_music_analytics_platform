# Pulse Music Analytics — Source Data Generator Configurations

These configurations define the fixed row counts used by the source-data
generation orchestration. The `payments` dataset is intentionally excluded
because payment rows are derived from subscription billing histories and
should not have a fixed target row count.

## Small

Designed for quick development runs, debugging, and validating changes.

```python
FIXED_ROW_COUNTS = {
    "users": 500,
    "artists": 100,
    "albums": 300,
    "songs": 2_000,
    "playlists": 750,
    "podcasts": 50,
    "podcast_episodes": 500,
    "sessions": 5_000,
    "listening_history": 50_000,
    "podcast_listening_history": 7_500,
    "user_subscriptions": 1_000,
    "marketing_campaigns": 50,
}
```

## Medium — Standard Project Configuration

**Use this configuration for the remainder of the project** unless a larger
stress test is specifically needed.

```python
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
```

## Large

Stress-test configuration. This configuration has been successfully tested
through the full orchestration pipeline with zero errors. It took
approximately 650 seconds on the development system.

```python
FIXED_ROW_COUNTS = {
    "users": 5_000,
    "artists": 1_000,
    "albums": 3_000,
    "songs": 20_000,
    "playlists": 7_500,
    "podcasts": 500,
    "podcast_episodes": 5_000,
    "sessions": 100_000,
    "listening_history": 1_000_000,
    "podcast_listening_history": 150_000,
    "user_subscriptions": 10_000,
    "marketing_campaigns": 250,
}
```

## Configuration Summary

| Dataset | Small | Medium | Large |
|---|---:|---:|---:|
| users | 500 | 2,000 | 5,000 |
| artists | 100 | 500 | 1,000 |
| albums | 300 | 1,500 | 3,000 |
| songs | 2,000 | 10,000 | 20,000 |
| playlists | 750 | 3,000 | 7,500 |
| podcasts | 50 | 250 | 500 |
| podcast_episodes | 500 | 2,500 | 5,000 |
| sessions | 5,000 | 40,000 | 100,000 |
| listening_history | 50,000 | 400,000 | 1,000,000 |
| podcast_listening_history | 7,500 | 60,000 | 150,000 |
| user_subscriptions | 1,000 | 5,000 | 10,000 |
| marketing_campaigns | 50 | 150 | 250 |

## Notes

- `payments` is a derived dataset and is not included in any fixed row-count
  configuration.
- Exact row-count validation should apply only to datasets listed in
  `FIXED_ROW_COUNTS`.
- Use **small** when iteration speed is the priority.
- Use **medium** for normal development and testing.
- Use **large** only for deliberate stress/performance testing.
