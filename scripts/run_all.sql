-- ============================================================
-- ONE-SHOT EXECUTION SCRIPT
-- Snowflake Multimodal Video & Audio Intelligence Pipeline
-- ============================================================
-- Run this file via SnowSQL to execute all 12 phases in order:
--
--   snowsql -a YOUR_ACCOUNT -u YOUR_USER -f scripts/run_all.sql
--
-- ⚠️  PREREQUISITES:
--   1. Paid Snowflake account (trial accounts NOT supported)
--   2. ACCOUNTADMIN role or equivalent
--   3. Cortex AI enabled in your Snowflake region
--   4. gemini-3.1-pro model available in your region
--   5. At least one video file uploaded to VIDEO_STAGE
--      before Phase 2 runs
--
-- ⚠️  EXECUTION ORDER IS MANDATORY
--   Each phase depends on objects created in prior phases.
--   Do not skip or reorder phases.
-- ============================================================

!print '========================================================'
!print 'Starting Snowflake Media Intelligence Pipeline Setup'
!print '========================================================'

-- ============================================================
!print '[Phase 1] Infrastructure Setup...'
-- ============================================================
!source sql/phases/01_infrastructure_setup.sql

-- ============================================================
!print '[Phase 2] Building Media Catalogs...'
!print 'NOTE: Ensure videos are uploaded to VIDEO_STAGE first.'
!print '  PUT file:///path/to/video.mp4 @MEDIA_INTELLIGENCE.BRAND_INSIGHTS.VIDEO_STAGE AUTO_COMPRESS=FALSE;'
!print '  ALTER STAGE MEDIA_INTELLIGENCE.BRAND_INSIGHTS.VIDEO_STAGE REFRESH;'
-- ============================================================
!source sql/phases/02_media_catalog.sql

-- ============================================================
!print '[Phase 3] Running Brand Sentiment Analysis...'
!print '(This may take several minutes depending on video count)'
-- ============================================================
!source sql/phases/03_brand_sentiment_analysis.sql

-- ============================================================
!print '[Phase 4] Running Product & Trend Discovery...'
-- ============================================================
!source sql/phases/04_product_trend_discovery.sql

-- ============================================================
!print '[Phase 5] Running Compliance Monitoring...'
-- ============================================================
!source sql/phases/05_compliance_monitoring.sql

-- ============================================================
!print '[Phase 6] Running Content Safety Moderation...'
-- ============================================================
!source sql/phases/06_content_safety_moderation.sql

-- ============================================================
!print '[Phase 7] Running Audio Transcription...'
-- ============================================================
!source sql/phases/07_audio_transcription.sql

-- ============================================================
!print '[Phase 8] Building Combined Intelligence Table...'
-- ============================================================
!source sql/phases/08_combined_intelligence.sql

-- ============================================================
!print '[Phase 9] Creating Dashboard Views...'
-- ============================================================
!source sql/views/09_dashboard_views.sql

-- ============================================================
!print '[Phase 10] KPI queries available — run manually as needed'
-- ============================================================
-- KPI queries are not executed here automatically.
-- Run sql/kpi_queries/10_kpi_queries.sql manually in Snowsight.

-- ============================================================
!print '[Phase 11] Creating Incremental Processing Tasks...'
-- ============================================================
!source sql/tasks/11_incremental_tasks.sql

-- ============================================================
!print '[Phase 12] Configuring Role-Based Access Control...'
-- ============================================================
!source sql/access_control/12_rbac.sql

-- ============================================================
!print ''
!print '========================================================'
!print 'Pipeline setup complete!'
!print ''
!print 'Next steps:'
!print '  1. Run KPI queries: sql/kpi_queries/10_kpi_queries.sql'
!print '  2. Connect your BI tool to the V_ views'
!print '  3. Assign roles to your team members (see Phase 12)'
!print '  4. Upload more videos — tasks will auto-process them'
!print '========================================================'
-- ============================================================
