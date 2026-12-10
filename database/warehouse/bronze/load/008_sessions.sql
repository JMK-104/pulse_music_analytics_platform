-- The purpose of this SQL script is to insert session data from the 'sessions' source table into the 'sessions' table in the bronze schema.

INSERT INTO bronze.sessions (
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
    session_id,
    session_start_timestamp,
    session_end_timestamp,
    device_type,
    operating_system,
    country,
    user_id,
    created_at
FROM source.sessions  
;