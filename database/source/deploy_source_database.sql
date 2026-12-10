-- ==========================================================
-- Source Database Deployment Script

-- Description: Builds the complete source database schema.

-- Execution Order:
--     1. Tables
--     2. Constraints
--     3. Indexes
--     4. Triggers
-- ==========================================================

\echo ''
\echo 'Pulse Music Source Database...'

\echo ''
\echo 'CREATING TABLES...'
\echo ''

\ir ddl/001_users.sql
\ir ddl/002_artists.sql
\ir ddl/003_albums.sql
\ir ddl/004_songs.sql
\ir ddl/005_playlists.sql
\ir ddl/006_podcasts.sql
\ir ddl/007_podcast_episodes.sql
\ir ddl/008_sessions.sql
\ir ddl/009_listening_history.sql
\ir ddl/010_podcast_listening_history.sql
\ir ddl/011_user_subscriptions.sql
\ir ddl/012_payments.sql
\ir ddl/013_marketing_campaigns.sql
\ir ddl/015_campaign_performance.sql

\echo ''
\echo 'CREATING CONSTRAINTS...'
\echo ''

\ir constraints/001_foreign_keys.sql
\ir constraints/002_check_constraints.sql

\echo ''
\echo 'CHECKING CONSTRAINTS...'
\echo 'CONSTRAINTS SUCCESSFULLY CREATED'

\echo ''
\echo 'CREATING INDEXES...'
\echo ''


\ir indexes/001_indexes.sql
\echo 'INDEXES SUCCESSFULLY CREATED'

\echo ''
\echo 'CREATING TRIGGERS...'
\echo ''
\echo 'CREATING TRIGGER FUNCTION: update_updated_at_column()...'
\ir triggers/001_update_timestamp_function.sql
\echo 'TRIGGER FUNCTION SUCCESSFULL CREATED'
\echo ''
\echo 'CREATING TRIGGER: update_updated_at_column_trigger...'
\ir triggers/002_updated_at_triggers.sql
\echo 'TRIGGERS SUCCESSFULLY CREATED'

\echo ''
\echo 'POPULATING TABLES...'
\echo ''
\ir ../source/load/001_users.sql
\ir ../source/load/002_artists.sql
\ir ../source/load/003_albums.sql
\ir ../source/load/004_songs.sql
\ir ../source/load/005_playlists.sql
\ir ../source/load/006_podcasts.sql
\ir ../source/load/007_podcast_episodes.sql
\ir ../source/load/008_sessions.sql
\ir ../source/load/009_listening_history.sql
\ir ../source/load/010_podcast_listening_history.sql
\ir ../source/load/011_user_subscriptions.sql
\ir ../source/load/012_payments.sql
\ir ../source/load/013_marketing_campaigns.sql
\ir ../source/load/015_campaign_performance.sql
\echo ''
\echo 'TABLES POPULATED SUCCESSFULLY'
\echo ''

\echo '==========================================='
\echo 'SOURCE DATABASE DEPLOYMENT SUCCESSFUL'
\echo '==========================================='