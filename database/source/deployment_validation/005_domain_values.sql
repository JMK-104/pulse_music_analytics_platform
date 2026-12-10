-- ==========================================================
-- Pulse Music Analytics
-- Source Database Deployment Validation
--
-- 005 - Domain Values
--
-- Purpose:
--     Validate that categorical fields contain only values
--     permitted by the source database/domain definitions.
--
-- Notes:
--     NULL values are intentionally excluded from these checks.
--     Missing values are handled separately by required-field
--     and data-quality validation.
-- ==========================================================

\echo ''
\echo '=========================================='
\echo 'VALIDATION: DOMAIN VALUES'
\echo '=========================================='
\echo ''


-- ==========================================================
-- 1. Users - Gender
-- ==========================================================

SELECT
    'users.gender' AS field_name,
    COUNT(*) AS invalid_values,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.users
WHERE gender IS NOT NULL
  AND gender NOT IN (
      'Male',
      'Female',
      'Non-binary',
      'Other',
      'Prefer not to say'
  )
;


-- ==========================================================
-- 2. Playlists - Playlist Type
-- ==========================================================

SELECT
    'playlists.playlist_type' AS field_name,
    COUNT(*) AS invalid_values,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.playlists
WHERE playlist_type IS NOT NULL
  AND playlist_type NOT IN (
      'User',
      'Editorial',
      'Algorithmic'
  )
;



-- ==========================================================
-- 3. Podcasts - Language
-- ==========================================================

SELECT
    'podcasts.language' AS field_name,
    COUNT(*) AS invalid_values,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.podcasts
WHERE language IS NOT NULL
  AND language NOT IN (
      'English',
      'French',
      'Spanish',
      'German',
      'Portuguese'
  )
;


-- ==========================================================
-- 4. Sessions - Device Type
-- ==========================================================

SELECT
    'sessions.device_type' AS field_name,
    COUNT(*) AS invalid_values,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.sessions
WHERE device_type IS NOT NULL
  AND device_type NOT IN (
      'Mobile',
      'Desktop',
      'Tablet',
      'Smart Speaker',
      'Web'
  )
;


-- ==========================================================
-- 5. Sessions - Operating System
-- ==========================================================

SELECT
    'sessions.operating_system' AS field_name,
    COUNT(*) AS invalid_values,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.sessions
WHERE operating_system IS NOT NULL
  AND operating_system NOT IN (
      'iOS',
      'Android',
      'Windows',
      'macOS',
      'Linux',
      'Other'
  )
;


-- ==========================================================
-- 6. User Subscriptions - Plan Name
-- ==========================================================

SELECT
    'user_subscriptions.plan_name' AS field_name,
    COUNT(*) AS invalid_values,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.user_subscriptions
WHERE plan_name NOT IN (
    'Free',
    'Premium',
    'Family',
    'Student'
)
;


-- ==========================================================
-- 7. User Subscriptions - Billing Cycle
-- ==========================================================

SELECT
    'user_subscriptions.billing_cycle' AS field_name,
    COUNT(*) AS invalid_values,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.user_subscriptions
WHERE billing_cycle NOT IN (
    'Monthly',
    'Annual'
)
;


-- ==========================================================
-- 8. User Subscriptions - Subscription Status
-- ==========================================================

SELECT
    'user_subscriptions.subscription_status' AS field_name,
    COUNT(*) AS invalid_values,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.user_subscriptions
WHERE subscription_status NOT IN (
    'Active',
    'Cancelled',
    'Expired'
)
;


-- ==========================================================
-- 9. Payments - Payment Status
-- ==========================================================

SELECT
    'payments.payment_status' AS field_name,
    COUNT(*) AS invalid_values,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.payments
WHERE payment_status IS NOT NULL
  AND payment_status NOT IN (
      'Completed',
      'Failed',
      'Refunded'
  )
;



-- ==========================================================
-- Complete
-- ==========================================================

\echo ''
\echo 'DOMAIN VALUE VALIDATION COMPLETE.'
\echo ''