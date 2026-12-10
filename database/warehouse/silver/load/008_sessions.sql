-- The purpose of this SQL script is to load cleand data from the sessions bronze table into the 'sessions' table in the silver schema.

INSERT INTO silver.sessions (
    session_id,
    session_start_timestamp,
    session_end_timestamp,
    device_type,
    operating_system,
    country,
    user_id,
    created_at
)
SELECT
    s.session_id,
    s.session_start_timestamp,
    s.session_end_timestamp,
    COALESCE(s.device_type, 'Unknown'),
    COALESCE(s.operating_system, 'Unknown'),
    COALESCE(s.country, 'Unknown'),
    s.user_id,
    s.created_at
FROM bronze.sessions s
INNER JOIN bronze.users u
    ON u.user_id = s.user_id
WHERE s.session_start_timestamp >=
      (u.registration_date::TIMESTAMP AT TIME ZONE 'UTC')
;