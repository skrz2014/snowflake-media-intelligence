-- ============================================================
-- PHASE 6: Content Safety & Moderation
-- Snowflake Multimodal Video & Audio Intelligence Pipeline
-- ============================================================
-- Depends on: Phase 2 (VIDEO_CATALOG must exist and be populated)
-- Model: gemini-3.1-pro (video/audio multimodal)
-- Output: Structured JSON covering 9 moderation dimensions,
--         platform suitability, age rating, and moderation action
--         (approve / flag_for_review / restrict / remove)
-- ============================================================

USE SCHEMA MEDIA_INTELLIGENCE.BRAND_INSIGHTS;
USE WAREHOUSE AI_MEDIA_WH;

CREATE OR REPLACE TABLE CONTENT_MODERATION_RESULTS AS
SELECT
    file_path,
    file_name,
    AI_COMPLETE(
        'gemini-3.1-pro',
        'You are a content safety classifier. Analyze this video for harmful, unsafe, or policy-violating content.
Classify across all major moderation dimensions. Be thorough and flag anything that could pose risk
for a brand or platform. Respond in JSON only.',
        video_file,
        {},
        {
            'type': 'json',
            'schema': {
                'type': 'object',
                'properties': {
                    'overall_safety_rating': {
                        'type': 'string',
                        'enum': ['safe', 'low_risk', 'medium_risk', 'high_risk', 'unsafe']
                    },
                    'harmful_content_detected': {'type': 'boolean'},
                    'moderation_categories': {
                        'type': 'object',
                        'properties': {
                            'violence':             {'type': 'string', 'enum': ['none', 'mild', 'moderate', 'severe']},
                            'sexual_content':       {'type': 'string', 'enum': ['none', 'suggestive', 'explicit']},
                            'hate_speech':          {'type': 'string', 'enum': ['none', 'mild', 'moderate', 'severe']},
                            'self_harm':            {'type': 'string', 'enum': ['none', 'referenced', 'depicted']},
                            'dangerous_activities': {'type': 'string', 'enum': ['none', 'mild', 'moderate', 'severe']},
                            'substance_use':        {'type': 'string', 'enum': ['none', 'referenced', 'depicted', 'promoted']},
                            'profanity':            {'type': 'string', 'enum': ['none', 'mild', 'moderate', 'heavy']},
                            'misinformation_risk':  {'type': 'string', 'enum': ['none', 'low', 'medium', 'high']},
                            'child_safety':         {'type': 'string', 'enum': ['safe', 'concern', 'violation']}
                        },
                        'required': [
                            'violence', 'sexual_content', 'hate_speech', 'self_harm',
                            'dangerous_activities', 'substance_use', 'profanity',
                            'misinformation_risk', 'child_safety'
                        ]
                    },
                    'flagged_moments': {
                        'type': 'array',
                        'items': {
                            'type': 'object',
                            'properties': {
                                'timestamp_approx': {'type': 'string'},
                                'category':         {'type': 'string'},
                                'severity':         {'type': 'string'},
                                'description':      {'type': 'string'}
                            },
                            'required': ['category', 'severity', 'description']
                        }
                    },
                    'platform_suitability': {
                        'type': 'object',
                        'properties': {
                            'youtube':   {'type': 'boolean'},
                            'tiktok':    {'type': 'boolean'},
                            'instagram': {'type': 'boolean'},
                            'facebook':  {'type': 'boolean'},
                            'linkedin':  {'type': 'boolean'}
                        }
                    },
                    'age_rating': {
                        'type': 'string',
                        'enum': ['all_ages', '13_plus', '16_plus', '18_plus']
                    },
                    'moderation_action': {
                        'type': 'string',
                        'enum': ['approve', 'flag_for_review', 'restrict', 'remove']
                    }
                },
                'required': [
                    'overall_safety_rating', 'harmful_content_detected', 'moderation_categories',
                    'flagged_moments', 'platform_suitability', 'age_rating', 'moderation_action'
                ]
            }
        }
    ) AS moderation_json,
    CURRENT_TIMESTAMP() AS analyzed_at
FROM VIDEO_CATALOG;
