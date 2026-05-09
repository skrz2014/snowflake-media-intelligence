-- ============================================================
-- PHASE 8: Combined Intelligence View
-- Snowflake Multimodal Video & Audio Intelligence Pipeline
-- ============================================================
-- Depends on:
--   Phase 3 → BRAND_SENTIMENT_RESULTS
--   Phase 4 → PRODUCT_TREND_RESULTS
--   Phase 5 → COMPLIANCE_RESULTS
--   Phase 6 → CONTENT_MODERATION_RESULTS
--   Phase 7 → VIDEO_TRANSCRIPTIONS
-- Output: VIDEO_FULL_INTELLIGENCE — one row per video with all
--         analysis dimensions joined, ready for reporting or export
-- ============================================================

USE SCHEMA MEDIA_INTELLIGENCE.BRAND_INSIGHTS;
USE WAREHOUSE AI_MEDIA_WH;

CREATE OR REPLACE TABLE VIDEO_FULL_INTELLIGENCE AS
SELECT
    v.file_path,
    v.file_name,
    v.file_size_bytes,
    v.ingested_at,
    bs.brand_sentiment_json,
    pt.trend_json,
    cr.compliance_json,
    cm.moderation_json,
    vt.transcription_result,
    CURRENT_TIMESTAMP() AS report_generated_at
FROM VIDEO_CATALOG v
LEFT JOIN BRAND_SENTIMENT_RESULTS      bs ON v.file_path = bs.file_path
LEFT JOIN PRODUCT_TREND_RESULTS        pt ON v.file_path = pt.file_path
LEFT JOIN COMPLIANCE_RESULTS           cr ON v.file_path = cr.file_path
LEFT JOIN CONTENT_MODERATION_RESULTS   cm ON v.file_path = cm.file_path
LEFT JOIN VIDEO_TRANSCRIPTIONS         vt ON v.file_path = vt.file_path;

-- Verify: check how many videos have all dimensions populated
SELECT
    COUNT(*)                                                    AS total_videos,
    COUNT(brand_sentiment_json)                                 AS with_brand_analysis,
    COUNT(trend_json)                                           AS with_trend_analysis,
    COUNT(compliance_json)                                      AS with_compliance,
    COUNT(moderation_json)                                      AS with_moderation,
    COUNT(transcription_result)                                 AS with_transcription
FROM VIDEO_FULL_INTELLIGENCE;
