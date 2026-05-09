-- ============================================================
-- PHASE 9: Dashboard-Ready Analytical Views
-- Snowflake Multimodal Video & Audio Intelligence Pipeline
-- ============================================================
-- Depends on:
--   Phase 3 → BRAND_SENTIMENT_RESULTS
--   Phase 4 → PRODUCT_TREND_RESULTS
--   Phase 5 → COMPLIANCE_RESULTS
--   Phase 6 → CONTENT_MODERATION_RESULTS
-- Uses LATERAL FLATTEN to explode JSON arrays into flat rows
-- ready for BI tools (Tableau, Looker, Streamlit, etc.)
-- ============================================================

USE SCHEMA MEDIA_INTELLIGENCE.BRAND_INSIGHTS;
USE WAREHOUSE AI_MEDIA_WH;

-- ============================================================
-- V_BRAND_SENTIMENT_FLAT
-- One row per brand detected per video
-- ============================================================
CREATE OR REPLACE VIEW V_BRAND_SENTIMENT_FLAT AS
SELECT
    file_path,
    file_name,
    brand_sentiment_json:primary_brand::STRING           AS primary_brand,
    brand_sentiment_json:overall_sentiment::STRING       AS overall_sentiment,
    brand_sentiment_json:sentiment_confidence::FLOAT     AS sentiment_confidence,
    brand_sentiment_json:competitive_positioning::STRING AS competitive_positioning,
    brand_sentiment_json:target_audience_inferred::STRING AS target_audience,
    brand_sentiment_json:content_category::STRING        AS content_category,
    b.value:brand_name::STRING                           AS detected_brand,
    b.value:sentiment::STRING                            AS brand_specific_sentiment,
    b.value:role::STRING                                 AS brand_role,
    b.value:screen_time_pct::FLOAT                       AS screen_time_pct,
    analyzed_at
FROM BRAND_SENTIMENT_RESULTS,
    LATERAL FLATTEN(input => brand_sentiment_json:brands_detected) b;

-- ============================================================
-- V_CONTENT_SAFETY_SUMMARY
-- One row per video with all moderation category scores
-- ============================================================
CREATE OR REPLACE VIEW V_CONTENT_SAFETY_SUMMARY AS
SELECT
    file_path,
    file_name,
    moderation_json:overall_safety_rating::STRING               AS safety_rating,
    moderation_json:harmful_content_detected::BOOLEAN           AS harmful_detected,
    moderation_json:age_rating::STRING                          AS age_rating,
    moderation_json:moderation_action::STRING                   AS moderation_action,
    moderation_json:moderation_categories:violence::STRING      AS violence_level,
    moderation_json:moderation_categories:sexual_content::STRING AS sexual_content_level,
    moderation_json:moderation_categories:hate_speech::STRING   AS hate_speech_level,
    moderation_json:moderation_categories:profanity::STRING     AS profanity_level,
    moderation_json:moderation_categories:self_harm::STRING     AS self_harm_level,
    moderation_json:moderation_categories:dangerous_activities::STRING AS dangerous_activities_level,
    moderation_json:moderation_categories:substance_use::STRING AS substance_use_level,
    moderation_json:moderation_categories:misinformation_risk::STRING AS misinformation_risk,
    moderation_json:moderation_categories:child_safety::STRING  AS child_safety,
    moderation_json:platform_suitability:youtube::BOOLEAN       AS youtube_safe,
    moderation_json:platform_suitability:tiktok::BOOLEAN        AS tiktok_safe,
    moderation_json:platform_suitability:instagram::BOOLEAN     AS instagram_safe,
    moderation_json:platform_suitability:facebook::BOOLEAN      AS facebook_safe,
    moderation_json:platform_suitability:linkedin::BOOLEAN      AS linkedin_safe,
    analyzed_at
FROM CONTENT_MODERATION_RESULTS;

-- ============================================================
-- V_COMPLIANCE_DASHBOARD
-- One row per video with compliance scoring and approval status
-- ============================================================
CREATE OR REPLACE VIEW V_COMPLIANCE_DASHBOARD AS
SELECT
    file_path,
    file_name,
    compliance_json:brand_placement_quality::STRING                     AS placement_quality,
    compliance_json:messaging_alignment::STRING                         AS messaging_alignment,
    compliance_json:tone_assessment:creator_tone::STRING                AS creator_tone,
    compliance_json:tone_assessment:tone_brand_fit::STRING              AS tone_fit,
    compliance_json:tone_assessment:tone_notes::STRING                  AS tone_notes,
    compliance_json:disclosure_compliance:disclosure_present::BOOLEAN   AS disclosure_present,
    compliance_json:disclosure_compliance:disclosure_type::STRING       AS disclosure_type,
    compliance_json:disclosure_compliance:disclosure_timing::STRING     AS disclosure_timing,
    compliance_json:disclosure_compliance:ftc_compliant::BOOLEAN        AS ftc_compliant,
    compliance_json:brand_safety_score::FLOAT                           AS brand_safety_score,
    compliance_json:approval_recommendation::STRING                     AS approval_recommendation,
    analyzed_at
FROM COMPLIANCE_RESULTS;

-- ============================================================
-- V_TREND_DISCOVERY
-- One row per product identified per video
-- ============================================================
CREATE OR REPLACE VIEW V_TREND_DISCOVERY AS
SELECT
    file_path,
    file_name,
    p.value:product_name::STRING          AS product_name,
    p.value:category::STRING              AS product_category,
    p.value:brand::STRING                 AS product_brand,
    p.value:usage_context::STRING         AS usage_context,
    p.value:is_sponsored::BOOLEAN         AS is_sponsored,
    p.value:novel_use_case::BOOLEAN       AS novel_use_case,
    p.value:novel_use_description::STRING AS novel_use_description,
    trend_json:campaign_opportunity_score::FLOAT  AS campaign_opportunity_score,
    trend_json:campaign_angle_suggestion::STRING  AS campaign_angle,
    analyzed_at
FROM PRODUCT_TREND_RESULTS,
    LATERAL FLATTEN(input => trend_json:products_identified) p;
