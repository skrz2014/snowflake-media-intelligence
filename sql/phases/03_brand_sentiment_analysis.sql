-- ============================================================
-- PHASE 3: Brand Sentiment Analysis
-- Snowflake Multimodal Video & Audio Intelligence Pipeline
-- ============================================================
-- Depends on: Phase 2 (VIDEO_CATALOG must exist and be populated)
-- Model: gemini-3.1-pro (video/audio multimodal)
-- Output: Structured JSON with brand detection, sentiment,
--         competitive positioning, and visual/audio cues
-- ============================================================

USE SCHEMA MEDIA_INTELLIGENCE.BRAND_INSIGHTS;
USE WAREHOUSE AI_MEDIA_WH;

CREATE OR REPLACE TABLE BRAND_SENTIMENT_RESULTS AS
SELECT
    file_path,
    file_name,
    ingested_at,
    AI_COMPLETE(
        'gemini-3.1-pro',
        'You are a brand intelligence analyst. Analyze this video for brand presence and sentiment.
Identify all brands (mentioned verbally OR shown visually). For each brand, determine:
- How it is positioned (positive, negative, neutral)
- Whether it is the primary subject or a competitor reference
- Sentiment drivers (what visual/audio cues inform the sentiment)
- Brand visibility type (logo, product placement, verbal mention, text overlay)
Respond in JSON only.',
        video_file,
        {},
        {
            'type': 'json',
            'schema': {
                'type': 'object',
                'properties': {
                    'primary_brand': {'type': 'string'},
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
                                'brand_name':       {'type': 'string'},
                                'sentiment':        {'type': 'string', 'enum': ['positive', 'neutral', 'negative']},
                                'role':             {'type': 'string', 'enum': ['primary', 'competitor', 'incidental']},
                                'visibility_types': {'type': 'array', 'items': {'type': 'string'}},
                                'sentiment_drivers':{'type': 'array', 'items': {'type': 'string'}},
                                'screen_time_pct':  {'type': 'number'}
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
FROM VIDEO_CATALOG;
