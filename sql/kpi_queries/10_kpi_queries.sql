-- ============================================================
-- PHASE 10: Operational KPI Queries
-- Snowflake Multimodal Video & Audio Intelligence Pipeline
-- ============================================================
-- Depends on: Phase 9 (dashboard views must exist)
-- Ready-to-run queries for common reporting and monitoring needs
-- ============================================================

USE SCHEMA MEDIA_INTELLIGENCE.BRAND_INSIGHTS;
USE WAREHOUSE AI_MEDIA_WH;

-- ============================================================
-- KPI 1: Top brands by positive sentiment
-- ============================================================
SELECT
    detected_brand,
    COUNT(*)                                                                    AS total_appearances,
    SUM(CASE WHEN brand_specific_sentiment = 'positive' THEN 1 ELSE 0 END)     AS positive_count,
    SUM(CASE WHEN brand_specific_sentiment = 'neutral'  THEN 1 ELSE 0 END)     AS neutral_count,
    SUM(CASE WHEN brand_specific_sentiment = 'negative' THEN 1 ELSE 0 END)     AS negative_count,
    ROUND(positive_count / NULLIF(total_appearances, 0) * 100, 1)              AS positive_pct
FROM V_BRAND_SENTIMENT_FLAT
GROUP BY detected_brand
ORDER BY total_appearances DESC
LIMIT 20;

-- ============================================================
-- KPI 2: Content requiring moderation action (priority ordered)
-- ============================================================
SELECT
    file_name,
    safety_rating,
    moderation_action,
    violence_level,
    hate_speech_level,
    age_rating
FROM V_CONTENT_SAFETY_SUMMARY
WHERE moderation_action IN ('flag_for_review', 'restrict', 'remove')
ORDER BY
    CASE moderation_action
        WHEN 'remove'         THEN 1
        WHEN 'restrict'       THEN 2
        WHEN 'flag_for_review' THEN 3
    END,
    CASE safety_rating
        WHEN 'unsafe'       THEN 1
        WHEN 'high_risk'    THEN 2
        WHEN 'medium_risk'  THEN 3
        WHEN 'low_risk'     THEN 4
    END;

-- ============================================================
-- KPI 3: Compliance failures needing attention
-- ============================================================
SELECT
    file_name,
    placement_quality,
    ftc_compliant,
    brand_safety_score,
    approval_recommendation
FROM V_COMPLIANCE_DASHBOARD
WHERE approval_recommendation IN ('reject', 'escalate', 'approve_with_edits')
ORDER BY brand_safety_score ASC;

-- ============================================================
-- KPI 4: Emerging trends with high campaign opportunity
-- ============================================================
SELECT
    product_name,
    product_category,
    usage_context,
    novel_use_description,
    campaign_opportunity_score,
    campaign_angle
FROM V_TREND_DISCOVERY
WHERE novel_use_case = TRUE
  AND campaign_opportunity_score >= 7
ORDER BY campaign_opportunity_score DESC;

-- ============================================================
-- KPI 5: Platform suitability summary across all videos
-- ============================================================
SELECT
    COUNT(*)                                               AS total_videos,
    SUM(CASE WHEN youtube_safe   THEN 1 ELSE 0 END)        AS youtube_safe_count,
    SUM(CASE WHEN tiktok_safe    THEN 1 ELSE 0 END)        AS tiktok_safe_count,
    SUM(CASE WHEN instagram_safe THEN 1 ELSE 0 END)        AS instagram_safe_count,
    SUM(CASE WHEN facebook_safe  THEN 1 ELSE 0 END)        AS facebook_safe_count,
    SUM(CASE WHEN linkedin_safe  THEN 1 ELSE 0 END)        AS linkedin_safe_count,
    ROUND(youtube_safe_count   / NULLIF(total_videos, 0) * 100, 1) AS youtube_safe_pct,
    ROUND(tiktok_safe_count    / NULLIF(total_videos, 0) * 100, 1) AS tiktok_safe_pct,
    ROUND(instagram_safe_count / NULLIF(total_videos, 0) * 100, 1) AS instagram_safe_pct
FROM V_CONTENT_SAFETY_SUMMARY;

-- ============================================================
-- KPI 6: FTC disclosure compliance rate
-- ============================================================
SELECT
    COUNT(*)                                                            AS total_influencer_videos,
    SUM(CASE WHEN disclosure_present THEN 1 ELSE 0 END)                AS disclosed_count,
    SUM(CASE WHEN ftc_compliant      THEN 1 ELSE 0 END)                AS ftc_compliant_count,
    ROUND(ftc_compliant_count / NULLIF(total_influencer_videos, 0) * 100, 1) AS ftc_compliance_rate
FROM V_COMPLIANCE_DASHBOARD;
