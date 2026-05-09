-- ============================================================
-- PHASE 4: Product & Trend Discovery
-- Snowflake Multimodal Video & Audio Intelligence Pipeline
-- ============================================================
-- Depends on: Phase 2 (VIDEO_CATALOG must exist and be populated)
-- Model: gemini-3.1-pro (video/audio multimodal)
-- Output: Structured JSON with products, trends, creator
--         demographics, and campaign opportunity scoring
-- ============================================================

USE SCHEMA MEDIA_INTELLIGENCE.BRAND_INSIGHTS;
USE WAREHOUSE AI_MEDIA_WH;

CREATE OR REPLACE TABLE PRODUCT_TREND_RESULTS AS
SELECT
    file_path,
    file_name,
    AI_COMPLETE(
        'gemini-3.1-pro',
        'You are a consumer trends researcher. Analyze this video to identify products being used
and emerging trends. Focus on:
- Products shown in use (whether sponsored or organic)
- Context of usage (location, activity, occasion)
- Unexpected or novel use cases
- Emerging behavioral patterns or aesthetic trends
- Demographics and lifestyle signals of the content creator/subjects
Respond in JSON only.',
        video_file,
        {},
        {
            'type': 'json',
            'schema': {
                'type': 'object',
                'properties': {
                    'products_identified': {
                        'type': 'array',
                        'items': {
                            'type': 'object',
                            'properties': {
                                'product_name':          {'type': 'string'},
                                'category':              {'type': 'string'},
                                'brand':                 {'type': 'string'},
                                'usage_context':         {'type': 'string'},
                                'is_sponsored':          {'type': 'boolean'},
                                'novel_use_case':        {'type': 'boolean'},
                                'novel_use_description': {'type': 'string'}
                            },
                            'required': ['product_name', 'category', 'usage_context', 'is_sponsored']
                        }
                    },
                    'emerging_trends': {
                        'type': 'array',
                        'items': {
                            'type': 'object',
                            'properties': {
                                'trend_name':     {'type': 'string'},
                                'trend_category': {
                                    'type': 'string',
                                    'enum': ['aesthetic', 'behavioral', 'product_usage', 'lifestyle', 'cultural']
                                },
                                'confidence': {'type': 'string', 'enum': ['low', 'medium', 'high']},
                                'evidence':   {'type': 'string'}
                            },
                            'required': ['trend_name', 'trend_category', 'confidence', 'evidence']
                        }
                    },
                    'creator_demographics': {
                        'type': 'object',
                        'properties': {
                            'estimated_age_range': {'type': 'string'},
                            'lifestyle_signals':   {'type': 'array', 'items': {'type': 'string'}},
                            'setting':             {'type': 'string'},
                            'content_style':       {'type': 'string'}
                        }
                    },
                    'campaign_opportunity_score':  {'type': 'number'},
                    'campaign_angle_suggestion':   {'type': 'string'}
                },
                'required': [
                    'products_identified', 'emerging_trends', 'creator_demographics',
                    'campaign_opportunity_score', 'campaign_angle_suggestion'
                ]
            }
        }
    ) AS trend_json,
    CURRENT_TIMESTAMP() AS analyzed_at
FROM VIDEO_CATALOG;
