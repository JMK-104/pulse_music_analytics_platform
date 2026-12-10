# Dimension Table — `dim_user`

## Business Purpose

The `dim_user` table stores descriptive information about Pulse Music users.

It is one of the primary conformed dimensions in the warehouse and supports analysis across listening behavior, subscriptions, payments, sessions, and podcast engagement.

This dimension uses Slowly Changing Dimension Type 2 (SCD Type 2) methodology to preserve historical user attributes.

---

## Grain

**One row represents one version of a user profile.**

Example:

| user_key | user_id | country       | is_current |
| -------- | ------- | ------------- | ---------- |
| 101      | U123    | Canada        | FALSE      |
| 205      | U123    | United States | TRUE       |

---

## Source

Derived from the operational `Users` table during ETL.

---

## Primary Key

`user_key`

---

## Referenced By

* fact_listening
* fact_session
* fact_subscription_event
* fact_payment
* fact_podcast_play

---

## Column Definitions

| Column                    | Data Type    | Nullable |  PK |  FK | Default        | Description                                  |
| ------------------------- | ------------ | :------: | :-: | :-: | -------------- | -------------------------------------------- |
| user_key                  | INTEGER      |    No    |  ✓  |     | Auto-generated | Surrogate key.                               |
| user_id                   | UUID         |    No    |     |     |                | Business identifier from operational system. |
| signup_date               | DATE         |    No    |     |     |                | Date user registered.                        |
| date_of_birth             | DATE         |    Yes   |     |     |                | User birth date.                             |
| age_group                 | VARCHAR(20)  |    No    |     |     |                | Derived demographic grouping.                |
| gender                    | VARCHAR(20)  |    Yes   |     |     |                | User gender.                                 |
| country                   | VARCHAR(100) |    No    |     |     |                | User country.                                |
| city                      | VARCHAR(100) |    Yes   |     |     |                | User city.                                   |
| effective_start_timestamp | DATE         |    No    |     |     |                | Date this record became active.              |
| effective_end_timestamp   | DATE         |    Yes   |     |     | NULL           | Date this record stopped being active.       |

---

## Business Rules

* Each user can have multiple historical records.
* Only one record per user may have `is_current = TRUE`.
* Changes to tracked attributes create a new version.
* Historical fact records must join to the correct user version.

Tracked attributes:

* Country
* City
* Age group
* Gender

---

## Data Quality Rules

| Rule                             | Expected Result |
| -------------------------------- | --------------- |
| Only one current record per user | Pass            |
| Effective dates do not overlap   | Pass            |
| User ID cannot be NULL           | Pass            |
| No duplicate active users        | Pass            |

---

## Estimated Size

Approximately **100,000–150,000 rows** after SCD Type 2 implementation.
