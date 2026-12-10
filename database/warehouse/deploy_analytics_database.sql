-- ==========================================================
-- Analytics Database Deployment Script

-- Description: Builds the complete analytics database.

-- Execution Order:
--     1. Bronze Tables
--      a. DDL
--      b. Data Population
--      c. Bronze Validation
--     2. Silver Tables
--      a. DDL
--      b. Data Population
--      c. Silver Validation
--     3. Gold Tables
--      a. DDL
--      b. Data Population
--      c. Gold Validation
-- ==========================================================

\echo ''
\echo 'Pulse Music Analytics Database...'
\echo ''

\echo 'CREATING BRONZE TABLES...'

-- ddl files for each bronze table
\echo ''
\ir ../warehouse/bronze/ddl/001_users.sql
\ir ../warehouse/bronze/ddl/002_artists.sql
\ir ../warehouse/bronze/ddl/003_albums.sql
\ir ../warehouse/bronze/ddl/004_songs.sql
\ir ../warehouse/bronze/ddl/005_playlists.sql
\ir ../warehouse/bronze/ddl/006_podcasts.sql
\ir ../warehouse/bronze/ddl/007_podcast_episodes.sql
\ir ../warehouse/bronze/ddl/008_sessions.sql
\ir ../warehouse/bronze/ddl/009_listening_history.sql
\ir ../warehouse/bronze/ddl/010_podcast_listening_history.sql
\ir ../warehouse/bronze/ddl/011_user_subscriptions.sql
\ir ../warehouse/bronze/ddl/012_payments.sql
\ir ../warehouse/bronze/ddl/013_marketing_campaigns.sql
\ir ../warehouse/bronze/ddl/015_campaign_performance.sql

\echo ''
\echo 'POPULATING BRONZE TABLES...'

-- Insert source data into bronze tables, one at a time, in the order of dependencies
\echo ''
\ir ../warehouse/bronze/load/001_users.sql
\ir ../warehouse/bronze/load/002_artists.sql
\ir ../warehouse/bronze/load/003_albums.sql
\ir ../warehouse/bronze/load/004_songs.sql
\ir ../warehouse/bronze/load/005_playlists.sql
\ir ../warehouse/bronze/load/006_podcasts.sql
\ir ../warehouse/bronze/load/007_podcast_episodes.sql
\ir ../warehouse/bronze/load/008_sessions.sql
\ir ../warehouse/bronze/load/009_listening_history.sql
\ir ../warehouse/bronze/load/010_podcast_listening_history.sql
\ir ../warehouse/bronze/load/011_user_subscriptions.sql
\ir ../warehouse/bronze/load/012_payments.sql
\ir ../warehouse/bronze/load/013_marketing_campaigns.sql
\ir ../warehouse/bronze/load/015_campaign_performance.sql
\echo 'BRONZE TABLES POPULATED SUCCESSFULLY'

\echo ''
\echo 'VALIDATING BRONZE TABLES...'
-- validation files for each bronze table
\ir ../warehouse/bronze/validation/001_users.sql
\ir ../warehouse/bronze/validation/002_artists.sql
\ir ../warehouse/bronze/validation/003_albums.sql
\ir ../warehouse/bronze/validation/004_songs.sql
\ir ../warehouse/bronze/validation/005_playlists.sql
\ir ../warehouse/bronze/validation/006_podcasts.sql
\ir ../warehouse/bronze/validation/007_podcast_episodes.sql
\ir ../warehouse/bronze/validation/008_sessions.sql
\ir ../warehouse/bronze/validation/009_listening_history.sql
\ir ../warehouse/bronze/validation/010_podcast_listening_history.sql
\ir ../warehouse/bronze/validation/011_user_subscriptions.sql
\ir ../warehouse/bronze/validation/012_payments.sql
\ir ../warehouse/bronze/validation/013_marketing_campaigns.sql
\echo 'BRONZE TABLES VALIDATED SUCCESSFULLY'

\echo ''
\echo 'BRONZE SCHEMA SUCCESSFULLY CREATED'
\echo ''
\echo 'CREATING SILVER TABLES...'
\echo ''

-- ddl files for each silver table
\ir ../warehouse/silver/ddl/001_users.sql
\ir ../warehouse/silver/ddl/002_artists.sql
\ir ../warehouse/silver/ddl/003_albums.sql
\ir ../warehouse/silver/ddl/004_songs.sql
\ir ../warehouse/silver/ddl/005_playlists.sql
\ir ../warehouse/silver/ddl/006_podcasts.sql
\ir ../warehouse/silver/ddl/007_podcast_episodes.sql
\ir ../warehouse/silver/ddl/008_sessions.sql
\ir ../warehouse/silver/ddl/009_listening_history.sql
\ir ../warehouse/silver/ddl/010_podcast_listening_history.sql
\ir ../warehouse/silver/ddl/011_user_subscriptions.sql
\ir ../warehouse/silver/ddl/012_payments.sql
\ir ../warehouse/silver/ddl/013_marketing_campaigns.sql
\ir ../warehouse/silver/ddl/014_exchange_rates.sql
\ir ../warehouse/silver/ddl/015_campaign_performance.sql

\echo ''
\echo 'POPULATING SILVER TABLES...'
\echo ''

-- Insert bronze data into silver tables, one at a time, including transformations
\ir ../warehouse/silver/load/001_users.sql
\ir ../warehouse/silver/load/002_artists.sql
\ir ../warehouse/silver/load/003_albums.sql
\ir ../warehouse/silver/load/004_songs.sql
\ir ../warehouse/silver/load/005_playlists.sql
\ir ../warehouse/silver/load/006_podcasts.sql
\ir ../warehouse/silver/load/007_podcast_episodes.sql
\ir ../warehouse/silver/load/008_sessions.sql
\ir ../warehouse/silver/load/009_listening_history.sql
\ir ../warehouse/silver/load/009_5_update_songs.sql
\ir ../warehouse/silver/load/010_podcast_listening_history.sql
\ir ../warehouse/silver/load/011_user_subscriptions.sql
\ir ../warehouse/silver/load/012_payments.sql
\ir ../warehouse/silver/load/013_marketing_campaigns.sql
\ir ../warehouse/silver/load/014_exchange_rates.sql
\ir ../warehouse/silver/load/015_campaign_performance.sql

\echo 'SILVER TABLES POPULATED SUCCESSFULLY'
\echo ''
\echo 'VALIDATING SILVER TABLES...'
-- validation files for silver schema
\ir ../warehouse/silver/validations/business_rule_validations.sql
\ir ../warehouse/silver/validations/categorical_standardization.sql
\ir ../warehouse/silver/validations/referential_integrity.sql
\echo 'SILVER TABLES VALIDATED SUCCESSFULLY'
\echo ''

\echo 'SILVER SCHEMA SUCCESSFULLY CREATED'
\echo ''
\echo 'CREATING GOLD TABLES...'
\echo ''

-- ddl files for each gold table
\ir ../warehouse/gold/ddl/dimensions/dim_date.sql
\ir ../warehouse/gold/ddl/dimensions/dim_time.sql
\ir ../warehouse/gold/ddl/dimensions/dim_device.sql
\ir ../warehouse/gold/ddl/dimensions/dim_plan.sql
\ir ../warehouse/gold/ddl/dimensions/dim_source.sql
\ir ../warehouse/gold/ddl/dimensions/dim_payment_method.sql
\ir ../warehouse/gold/ddl/dimensions/dim_campaign.sql
\ir ../warehouse/gold/ddl/dimensions/dim_user.sql
\ir ../warehouse/gold/ddl/dimensions/dim_artist.sql
\ir ../warehouse/gold/ddl/dimensions/dim_podcast.sql
\ir ../warehouse/gold/ddl/dimensions/dim_album.sql
\ir ../warehouse/gold/ddl/dimensions/dim_song.sql
\ir ../warehouse/gold/ddl/dimensions/dim_playlist.sql
\ir ../warehouse/gold/ddl/dimensions/dim_episode.sql
\ir ../warehouse/gold/ddl/facts/fact_listening.sql
\ir ../warehouse/gold/ddl/facts/fact_session.sql
\ir ../warehouse/gold/ddl/facts/fact_subscription_event.sql
\ir ../warehouse/gold/ddl/facts/fact_payment.sql
\ir ../warehouse/gold/ddl/facts/fact_campaign_performance.sql
\ir ../warehouse/gold/ddl/facts/fact_podcast_play.sql

\echo ''
\echo 'POPULATING GOLD TABLES...'
\echo ''

-- Insert Silver data into gold tables, one at a time, including transformations
\ir ../warehouse/gold/load/dimensions/dim_date.sql
\ir ../warehouse/gold/load/dimensions/dim_time.sql
\ir ../warehouse/gold/load/dimensions/dim_device.sql
\ir ../warehouse/gold/load/dimensions/dim_plan.sql
\ir ../warehouse/gold/load/dimensions/dim_source.sql
\ir ../warehouse/gold/load/dimensions/dim_payment_method.sql
\ir ../warehouse/gold/load/dimensions/dim_campaign.sql
\ir ../warehouse/gold/load/dimensions/dim_user.sql
\ir ../warehouse/gold/load/dimensions/dim_artist.sql
\ir ../warehouse/gold/load/dimensions/dim_podcast.sql
\ir ../warehouse/gold/load/dimensions/dim_album.sql
\ir ../warehouse/gold/load/dimensions/dim_song.sql
\ir ../warehouse/gold/load/dimensions/dim_playlist.sql
\ir ../warehouse/gold/load/dimensions/dim_episode.sql
\ir ../warehouse/gold/load/facts/fact_listening.sql
\ir ../warehouse/gold/load/facts/fact_session.sql
\ir ../warehouse/gold/load/facts/fact_subscription_event.sql
\ir ../warehouse/gold/load/facts/fact_payment.sql
\ir ../warehouse/gold/load/facts/fact_campaign_performance.sql
\ir ../warehouse/gold/load/facts/fact_podcast_play.sql

\echo 'GOLD TABLES POPULATED SUCCESSFULLY'
\echo ''

\echo 'VALIDATING GOLD TABLES...'
-- validation files for gold schema
\ir ../warehouse/gold/validations/business_rule_and_transformations.sql
\ir ../warehouse/gold/validations/dimensional_consistency.sql
\ir ../warehouse/gold/validations/referential_integrity.sql
\echo 'GOLD TABLES SUCCESSFULLY VALIDATED'
\echo ''

\echo 'GOLD SCHEMA SUCCESSFULLY CREATED'
\echo ''
\echo '==========================================='
\echo 'ANALYTICS DATABASE DEPLOYMENT COMPLETE'
\echo '==========================================='