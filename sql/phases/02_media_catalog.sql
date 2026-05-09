-- ============================================================
-- PHASE 2: Base Media Catalog
-- Snowflake Multimodal Video & Audio Intelligence Pipeline
-- ============================================================
-- Depends on: Phase 1 (infrastructure must be created first)
-- The TO_FILE() function creates file references that can be
-- passed directly into AI_COMPLETE and AI_TRANSCRIBE functions.
-- ============================================================

USE SCHEMA MEDIA_INTELLIGENCE.BRAND_INSIGHTS;
USE WAREHOUSE AI_MEDIA_WH;

-- ============================================================
-- Video Catalog
-- NOTE: Upload at least one video to VIDEO_STAGE before running
-- ============================================================
CREATE OR REPLACE TABLE VIDEO_CATALOG AS
SELECT
    TO_FILE('@VIDEO_STAGE', RELATIVE_PATH) AS video_file,
    RELATIVE_PATH                          AS file_path,
    SPLIT_PART(RELATIVE_PATH, '/', -1)     AS file_name,
    SIZE                                   AS file_size_bytes,
    LAST_MODIFIED                          AS ingested_at
FROM DIRECTORY(@VIDEO_STAGE);

-- ============================================================
-- Audio Catalog
-- NOTE: Upload at least one audio file to AUDIO_STAGE before running
-- ============================================================
CREATE OR REPLACE TABLE AUDIO_CATALOG AS
SELECT
    TO_FILE('@AUDIO_STAGE', RELATIVE_PATH) AS audio_file,
    RELATIVE_PATH                          AS file_path,
    SPLIT_PART(RELATIVE_PATH, '/', -1)     AS file_name,
    SIZE                                   AS file_size_bytes,
    LAST_MODIFIED                          AS ingested_at
FROM DIRECTORY(@AUDIO_STAGE);

-- Verify catalogs
SELECT 'VIDEO_CATALOG' AS catalog, COUNT(*) AS file_count FROM VIDEO_CATALOG
UNION ALL
SELECT 'AUDIO_CATALOG' AS catalog, COUNT(*) AS file_count FROM AUDIO_CATALOG;
