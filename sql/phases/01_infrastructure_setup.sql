-- ============================================================
-- PHASE 1: Infrastructure Setup
-- Snowflake Multimodal Video & Audio Intelligence Pipeline
-- ============================================================
-- Prerequisites:
--   - Paid Snowflake account (trial accounts do NOT support multimodal AI)
--   - ACCOUNTADMIN role or equivalent
--   - Cortex AI enabled in your region
-- ============================================================

USE ROLE ACCOUNTADMIN;

-- Database & Schema
CREATE DATABASE IF NOT EXISTS MEDIA_INTELLIGENCE;
CREATE SCHEMA IF NOT EXISTS MEDIA_INTELLIGENCE.BRAND_INSIGHTS;
USE SCHEMA MEDIA_INTELLIGENCE.BRAND_INSIGHTS;

-- Warehouse (medium size recommended for AI workloads)
CREATE WAREHOUSE IF NOT EXISTS AI_MEDIA_WH
    WAREHOUSE_SIZE = 'MEDIUM'
    AUTO_SUSPEND = 120
    AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE
    COMMENT = 'Warehouse for multimodal AI media processing workloads';

USE WAREHOUSE AI_MEDIA_WH;

-- ============================================================
-- Internal Stages (SSE encryption is REQUIRED for AI functions)
-- ============================================================

CREATE OR REPLACE STAGE VIDEO_STAGE
    DIRECTORY = (ENABLE = TRUE, AUTO_REFRESH = TRUE)
    ENCRYPTION = (TYPE = 'SNOWFLAKE_SSE')
    COMMENT = 'Marketing video assets for brand analysis';

CREATE OR REPLACE STAGE AUDIO_STAGE
    DIRECTORY = (ENABLE = TRUE, AUTO_REFRESH = TRUE)
    ENCRYPTION = (TYPE = 'SNOWFLAKE_SSE')
    COMMENT = 'Audio recordings for sentiment and brand mention analysis';

-- ============================================================
-- External Stage Example (S3) — uncomment and configure as needed
-- ============================================================
-- CREATE OR REPLACE STAGE VIDEO_STAGE_S3
--     STORAGE_INTEGRATION = my_s3_integration
--     URL = 's3://my-brand-media-bucket/videos/'
--     DIRECTORY = (ENABLE = TRUE, AUTO_REFRESH = TRUE)
--     ENCRYPTION = (TYPE = 'AWS_SSE_S3');
