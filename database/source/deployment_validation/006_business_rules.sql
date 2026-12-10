-- ==========================================================
-- Pulse Music Analytics
-- Source Database Deployment Validation
--
-- 006 - Business Rules
--
-- Purpose:
--     Validate business rules that cannot be fully enforced
--     through primary keys, foreign keys, NOT NULL constraints,
--     or domain validation alone.
--
-- Notes:
--     These checks validate the clean source dataset.
--     Intentional data-quality anomalies belong in the
--     data_validation layer and should not be introduced here.
-- ==========================================================

\echo ''
\echo '=========================================='
\echo 'VALIDATION: BUSINESS RULES'
\echo '=========================================='
\echo ''


-- ==========================================================
-- 1. User Registration Date
--
-- A user's registration date must fall within the
-- configured analytical period.
-- ==========================================================

SELECT
    'users.registration_date' AS business_rule,
    COUNT(*) AS invalid_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.users
WHERE registration_date < DATE '2023-01-01'
   OR registration_date > DATE '2025-12-31'
;


-- ==========================================================
-- 2. Subscription Start Date vs User Registration
--
-- A user's first subscription cannot begin before the
-- user's registration date.
-- ==========================================================

SELECT
    'user_subscriptions.start_date >= users.registration_date'
        AS business_rule,
    COUNT(*) AS invalid_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.user_subscriptions us
JOIN source.users u
    ON us.user_id = u.user_id
WHERE us.start_date < u.registration_date
;


-- ==========================================================
-- 3. Subscription End Date
--
-- A subscription cannot end before it starts.
-- ==========================================================

SELECT
    'user_subscriptions.end_date >= start_date'
        AS business_rule,
    COUNT(*) AS invalid_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.user_subscriptions
WHERE end_date IS NOT NULL
  AND end_date < start_date
;


-- ==========================================================
-- 4. Active Subscription End Date
--
-- Active subscriptions represent the current subscription
-- and therefore must have no end date.
-- ==========================================================

SELECT
    'Active subscriptions have NULL end_date'
        AS business_rule,
    COUNT(*) AS invalid_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.user_subscriptions
WHERE subscription_status = 'Active'
  AND end_date IS NOT NULL
;


-- ==========================================================
-- 5. Non-Active Subscription End Date
--
-- Cancelled, expired, and paused subscriptions must have
-- an end date.
-- ==========================================================

SELECT
    'Non-active subscriptions have non-NULL end_date'
        AS business_rule,
    COUNT(*) AS invalid_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.user_subscriptions
WHERE subscription_status <> 'Active'
  AND end_date IS NULL
;


-- ==========================================================
-- 6. Active Subscription Must Be Final
--
-- A user cannot have another subscription period after an
-- Active subscription.
-- ==========================================================

SELECT
    'Active subscription is final subscription for user'
        AS business_rule,
    COUNT(*) AS invalid_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM (
    SELECT
        us.user_id,
        us.start_date
    FROM source.user_subscriptions us
    WHERE us.subscription_status = 'Active'
) active_subscriptions
JOIN source.user_subscriptions later_subscription
    ON later_subscription.user_id = active_subscriptions.user_id
   AND later_subscription.start_date > active_subscriptions.start_date
;


-- ==========================================================
-- 7. Subscription Periods Must Not Overlap
--
-- Sequential subscription histories may contain gaps, but
-- subscription periods for the same user cannot overlap.
-- ==========================================================

SELECT
    'Subscription periods do not overlap'
        AS business_rule,
    COUNT(*) AS invalid_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM (
    SELECT
        us1.subscription_id,
        us1.user_id
    FROM source.user_subscriptions us1
    JOIN source.user_subscriptions us2
        ON us1.user_id = us2.user_id
       AND us1.subscription_id <> us2.subscription_id
       AND us1.start_date < us2.start_date
    WHERE us1.end_date IS NOT NULL
      AND us1.end_date >= us2.start_date
) overlapping_subscriptions
;


-- ==========================================================
-- 8. Subscription Transition Gap
--
-- Sequential subscription periods require at least one day
-- between the previous end date and the next start date.
-- ==========================================================

SELECT
    'Sequential subscriptions have at least one day between periods'
        AS business_rule,
    COUNT(*) AS invalid_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM (
    SELECT
        us1.subscription_id,
        us2.subscription_id
    FROM source.user_subscriptions us1
    JOIN source.user_subscriptions us2
        ON us1.user_id = us2.user_id
       AND us1.subscription_id <> us2.subscription_id
       AND us1.start_date < us2.start_date
    WHERE us1.end_date IS NOT NULL
      AND us2.start_date <= us1.end_date + INTERVAL '1 day'
) invalid_transitions
;


-- ==========================================================
-- 9. Free Plan Billing Cycle
--
-- Free subscriptions use Monthly because billing_cycle is
-- required by the source schema.
-- ==========================================================

SELECT
    'Free subscriptions use Monthly billing cycle'
        AS business_rule,
    COUNT(*) AS invalid_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.user_subscriptions
WHERE plan_name = 'Free'
  AND billing_cycle <> 'Monthly'
;


-- ==========================================================
-- 10. Free Subscriptions Do Not Auto-Renew
-- ==========================================================

SELECT
    'Free subscriptions have auto_renew = FALSE'
        AS business_rule,
    COUNT(*) AS invalid_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.user_subscriptions
WHERE plan_name = 'Free'
  AND auto_renew = TRUE
;


-- ==========================================================
-- 11. Terminal Subscriptions Do Not Auto-Renew
--
-- Cancelled, expired, and paused subscriptions cannot
-- have auto-renew enabled.
-- ==========================================================

SELECT
    'Terminal subscriptions have auto_renew = FALSE'
        AS business_rule,
    COUNT(*) AS invalid_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.user_subscriptions
WHERE subscription_status IN (
    'Cancelled',
    'Expired',
    'Paused'
)
  AND auto_renew = TRUE
;


-- ==========================================================
-- 12. Payment User Matches Subscription User
--
-- A payment must belong to the same user as its associated
-- subscription.
-- ==========================================================

SELECT
    'payments.user_id matches subscription.user_id'
        AS business_rule,
    COUNT(*) AS invalid_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.payments p
JOIN source.user_subscriptions us
    ON p.subscription_id = us.subscription_id
WHERE p.user_id <> us.user_id
;


-- ==========================================================
-- 13. Payment Date Within Subscription Period
--
-- A payment associated with a subscription must fall on or
-- after the subscription start date and, for ended
-- subscriptions, on or before the subscription end date.
--
-- Active subscriptions have NULL end_date, so only the
-- start-date boundary applies to them.
-- ==========================================================

SELECT
    'payments.payment_date falls within subscription period'
        AS business_rule,
    COUNT(*) AS invalid_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.payments p
JOIN source.user_subscriptions us
    ON p.subscription_id = us.subscription_id
WHERE p.payment_timestamp < us.start_date
   OR (
       us.end_date IS NOT NULL
       AND p.payment_timestamp > us.end_date
   )
;


-- ==========================================================
-- 14. Payments Only for Paid Plans
--
-- Free subscriptions should not generate payments.
-- ==========================================================

SELECT
    'Payments only belong to paid subscriptions'
        AS business_rule,
    COUNT(*) AS invalid_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.payments p
JOIN source.user_subscriptions us
    ON p.subscription_id = us.subscription_id
WHERE us.plan_name = 'Free'
;


-- ==========================================================
-- 15. Payment Amount
--
-- Payment amounts must be positive.
-- ==========================================================

SELECT
    'payments.amount > 0'
        AS business_rule,
    COUNT(*) AS invalid_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.payments
WHERE amount <= 0
;


-- ==========================================================
-- 16. Marketing Campaign Date Range
--
-- Campaigns cannot end before they start.
-- ==========================================================

SELECT
    'marketing_campaigns.end_date >= start_date'
        AS business_rule,
    COUNT(*) AS invalid_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.marketing_campaigns
WHERE end_date < start_date
;


-- ==========================================================
-- 17. Listening History Date Range
--
-- Listening activity must fall within the analytical
-- observation period.
-- ==========================================================

SELECT
    'listening_history.played_at within analytical period'
        AS business_rule,
    COUNT(*) AS invalid_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.listening_history
WHERE playback_timestamp < TIMESTAMPTZ '2023-01-01 00:00:00+00'
   OR playback_timestamp >= TIMESTAMPTZ '2026-01-01 00:00:00+00'
;


-- ==========================================================
-- 18. Podcast Listening History Date Range
--
-- Podcast listening activity must fall within the analytical
-- observation period.
-- ==========================================================

SELECT
    'podcast_listening_history.played_at within analytical period'
        AS business_rule,
    COUNT(*) AS invalid_rows,
    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM source.podcast_listening_history
WHERE playback_timestamp < TIMESTAMPTZ '2023-01-01 00:00:00+00'
   OR playback_timestamp >= TIMESTAMPTZ '2026-01-01 00:00:00+00'
;


-- ==========================================================
-- Complete
-- ==========================================================

\echo ''
\echo 'BUSINESS RULE VALIDATION COMPLETE.'
\echo ''