-- ============================================================
-- PHASE 11: Incremental Processing with Scheduled Tasks
-- Snowflake Multimodal Video & Audio Intelligence Pipeline
-- ============================================================
-- Depends on: All prior phases (tables and stages must exist)
-- Creates a Task DAG:
--   REFRESH_VIDEO_CATALOG (root, runs every 4 hours)
--       └── PROCESS_BRAND_SENTIMENT
--       └── PROCESS_TREND_RESULTS
--       └── PROCESS_COMPLIANCE_RESULTS
--       └── PROCESS_MODERATION_RESULTS
-- Only files NOT already in each results table are processed.
-- ============================================================

USE SCHEMA MEDIA_INTELLIGENCE.BRAND_INSIGHTS;
USE WAREHOUSE AI_MEDIA_WH;

-- ============================================================
-- Task 1: Refresh the video catalog with newly uploaded files
-- Runs every 4 hours on a cron schedule
-- ============================================================
CREATE OR REPLACE TASK REFRESH_VIDEO_CATALOG
    WAREHOUSE = AI_MEDIA_WH
    SCHEDULE  = 'USING CRON 0 */4 * * * America/Los_Angeles'
AS
    INSERT INTO VIDEO_CATALOG
    SELECT
        TO_FILE('@VIDEO_STAGE', RELATIVE_PATH) AS video_file,
        RELATIVE_PATH                          AS file_path,
        SPLIT_PART(RELATIVE_PATH, '/', -1)     AS file_name,
        SIZE                                   AS file_size_bytes,
        LAST_MODIFIED                          AS ingested_at
    FROM DIRECTORY(@VIDEO_STAGE)
    WHERE RELATIVE_PATH NOT IN (SELECT file_path FROM VIDEO_CATALOG);

-- ============================================================
-- Task 2: Process brand sentiment for new files only
-- Triggered after REFRESH_VIDEO_CATALOG completes
-- ============================================================
CREATE OR REPLACE TASK PROCESS_BRAND_SENTIMENT
    WAREHOUSE = AI_MEDIA_WH
    AFTER MEDIA_INTELLIGENCE.BRAND_INSIGHTS.REFRESH_VIDEO_CATALOG
AS
    INSERT INTO BRAND_SENTIMENT_RESULTS
    SELECT
        vc.file_path,
        vc.file_name,
        vc.ingested_at,
        AI_COMPLETE(
            'gemini-3.1-pro',
            'You are a brand intelligence analyst. Analyze this video for brand presence and sentiment.
Identify all brands (mentioned verbally OR shown visually). For each brand, determine:
- How it is positioned (positive, negative, neutral)
- Whether it is the primary subject or a competitor reference
- Sentiment drivers (what visual/audio cues inform the sentiment)
- Brand visibility type (logo, product placement, verbal mention, text overlay)
Respond in JSON only.',
            vc.video_file,
            {},
            {
                'type': 'json',
                'schema': {
                    'type': 'object',
                    'properties': {
                        'primary_brand':     {'type': 'string'},
                        'overall_sentiment': {
                            'type': 'string',
                            'enum': ['very_positive', 'positive', 'neutral', 'negative', 'very_negative']
                        },
                        'sentiment_confidence': {'type': 'number'},
                        'brands_detected': {
                            'type': 'array',
                            'items': {
                                'type': 'object',
                                'properties': {
                                    'brand_name':        {'type': 'string'},
                                    'sentiment':         {'type': 'string', 'enum': ['positive', 'neutral', 'negative']},
                                    'role':              {'type': 'string', 'enum': ['primary', 'competitor', 'incidental']},
                                    'visibility_types':  {'type': 'array', 'items': {'type': 'string'}},
                                    'sentiment_drivers': {'type': 'array', 'items': {'type': 'string'}},
                                    'screen_time_pct':   {'type': 'number'}
                                },
                                'required': ['brand_name', 'sentiment', 'role', 'visibility_types', 'sentiment_drivers']
                            }
                        },
                        'competitive_positioning':   {'type': 'string'},
                        'key_visual_cues':           {'type': 'array', 'items': {'type': 'string'}},
                        'key_audio_cues':            {'type': 'array', 'items': {'type': 'string'}},
                        'target_audience_inferred':  {'type': 'string'},
                        'content_category':          {'type': 'string'}
                    },
                    'required': [
                        'primary_brand', 'overall_sentiment', 'sentiment_confidence',
                        'brands_detected', 'competitive_positioning', 'key_visual_cues',
                        'key_audio_cues', 'target_audience_inferred', 'content_category'
                    ]
                }
            }
        ) AS brand_sentiment_json,
        CURRENT_TIMESTAMP() AS analyzed_at
    FROM VIDEO_CATALOG vc
    WHERE vc.file_path NOT IN (SELECT file_path FROM BRAND_SENTIMENT_RESULTS);

-- ============================================================
-- Task 3: Process trend analysis for new files only
-- ============================================================
CREATE OR REPLACE TASK PROCESS_TREND_RESULTS
    WAREHOUSE = AI_MEDIA_WH
    AFTER MEDIA_INTELLIGENCE.BRAND_INSIGHTS.REFRESH_VIDEO_CATALOG
AS
    INSERT INTO PRODUCT_TREND_RESULTS
    SELECT
        vc.file_path,
        vc.file_name,
        AI_COMPLETE(
            'gemini-3.1-pro',
            'You are a consumer trends researcher. Analyze this video to identify products being used
and emerging trends. Respond in JSON only.',
            vc.video_file,
            {},
            {
                'type': 'json',
                'schema': {
                    'type': 'object',
                    'properties': {
                        'products_identified':        {'type': 'array', 'items': {'type': 'object'}},
                        'emerging_trends':            {'type': 'array', 'items': {'type': 'object'}},
                        'creator_demographics':       {'type': 'object'},
                        'campaign_opportunity_score': {'type': 'number'},
                        'campaign_angle_suggestion':  {'type': 'string'}
                    }
                }
            }
        ) AS trend_json,
        CURRENT_TIMESTAMP() AS analyzed_at
    FROM VIDEO_CATALOG vc
    WHERE vc.file_path NOT IN (SELECT file_path FROM PRODUCT_TREND_RESULTS);

-- ============================================================
-- Task 4: Process compliance analysis for new files only
-- ============================================================
CREATE OR REPLACE TASK PROCESS_COMPLIANCE_RESULTS
    WAREHOUSE = AI_MEDIA_WH
    AFTER MEDIA_INTELLIGENCE.BRAND_INSIGHTS.REFRESH_VIDEO_CATALOG
AS
    INSERT INTO COMPLIANCE_RESULTS
    SELECT
        vc.file_path,
        vc.file_name,
        AI_COMPLETE(
            'gemini-3.1-pro',
            'You are a brand compliance auditor. Analyze this sponsored content video for guideline adherence.
Check brand placement, FTC disclosure, tone fit, and safety flags. Respond in JSON only.',
            vc.video_file,
            {},
            {
                'type': 'json',
                'schema': {
                    'type': 'object',
                    'properties': {
                        'brand_placement_quality':   {'type': 'string'},
                        'messaging_alignment':       {'type': 'string'},
                        'tone_assessment':           {'type': 'object'},
                        'disclosure_compliance':     {'type': 'object'},
                        'safety_flags':              {'type': 'array', 'items': {'type': 'object'}},
                        'brand_safety_score':        {'type': 'number'},
                        'approval_recommendation':   {'type': 'string'},
                        'required_edits':            {'type': 'array', 'items': {'type': 'string'}}
                    }
                }
            }
        ) AS compliance_json,
        CURRENT_TIMESTAMP() AS analyzed_at
    FROM VIDEO_CATALOG vc
    WHERE vc.file_path NOT IN (SELECT file_path FROM COMPLIANCE_RESULTS);

-- ============================================================
-- Task 5: Process content moderation for new files only
-- ============================================================
CREATE OR REPLACE TASK PROCESS_MODERATION_RESULTS
    WAREHOUSE = AI_MEDIA_WH
    AFTER MEDIA_INTELLIGENCE.BRAND_INSIGHTS.REFRESH_VIDEO_CATALOG
AS
    INSERT INTO CONTENT_MODERATION_RESULTS
    SELECT
        vc.file_path,
        vc.file_name,
        AI_COMPLETE(
            'gemini-3.1-pro',
            'You are a content safety classifier. Analyze this video for harmful, unsafe, or
policy-violating content across all moderation dimensions. Respond in JSON only.',
            vc.video_file,
            {},
            {
                'type': 'json',
                'schema': {
                    'type': 'object',
                    'properties': {
                        'overall_safety_rating':     {'type': 'string'},
                        'harmful_content_detected':  {'type': 'boolean'},
                        'moderation_categories':     {'type': 'object'},
                        'flagged_moments':           {'type': 'array', 'items': {'type': 'object'}},
                        'platform_suitability':      {'type': 'object'},
                        'age_rating':                {'type': 'string'},
                        'moderation_action':         {'type': 'string'}
                    }
                }
            }
        ) AS moderation_json,
        CURRENT_TIMESTAMP() AS analyzed_at
    FROM VIDEO_CATALOG vc
    WHERE vc.file_path NOT IN (SELECT file_path FROM CONTENT_MODERATION_RESULTS);

-- ============================================================
-- Enable all tasks (root task last)
-- ============================================================
ALTER TASK PROCESS_BRAND_SENTIMENT   RESUME;
ALTER TASK PROCESS_TREND_RESULTS     RESUME;
ALTER TASK PROCESS_COMPLIANCE_RESULTS RESUME;
ALTER TASK PROCESS_MODERATION_RESULTS RESUME;
ALTER TASK REFRESH_VIDEO_CATALOG     RESUME;  -- Enable root task last

-- ============================================================
-- To pause all tasks
-- ============================================================
-- ALTER TASK REFRESH_VIDEO_CATALOG      SUSPEND;
-- ALTER TASK PROCESS_BRAND_SENTIMENT    SUSPEND;
-- ALTER TASK PROCESS_TREND_RESULTS      SUSPEND;
-- ALTER TASK PROCESS_COMPLIANCE_RESULTS SUSPEND;
-- ALTER TASK PROCESS_MODERATION_RESULTS SUSPEND;

-- ============================================================
-- Monitor task run history
-- ============================================================
-- SELECT *
-- FROM TABLE(INFORMATION_SCHEMA.TASK_HISTORY(
--     SCHEDULED_TIME_RANGE_START => DATEADD('hour', -24, CURRENT_TIMESTAMP())
-- ))
-- ORDER BY SCHEDULED_TIME DESC;
