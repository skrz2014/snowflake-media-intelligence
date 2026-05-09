-- ============================================================
-- PHASE 5: Sponsored Content Compliance Monitoring
-- Snowflake Multimodal Video & Audio Intelligence Pipeline
-- ============================================================
-- Depends on: Phase 2 (VIDEO_CATALOG must exist and be populated)
-- Model: gemini-3.1-pro (video/audio multimodal)
-- Output: Structured JSON with brand placement quality, FTC
--         disclosure compliance, safety flags, and approval
--         recommendation (approve / approve_with_edits /
--         reject / escalate)
-- ============================================================

USE SCHEMA MEDIA_INTELLIGENCE.BRAND_INSIGHTS;
USE WAREHOUSE AI_MEDIA_WH;

CREATE OR REPLACE TABLE COMPLIANCE_RESULTS AS
SELECT
    file_path,
    file_name,
    AI_COMPLETE(
        'gemini-3.1-pro',
        'You are a brand compliance auditor. Analyze this sponsored content video for guideline adherence.
Evaluate:
- Brand placement quality (prominent, natural, forced, hidden)
- Messaging alignment with typical brand values (family-friendly, premium, edgy, etc.)
- Tone consistency (does the creator tone match brand expectations?)
- Disclosure compliance (is sponsorship clearly disclosed per FTC/ASA guidelines?)
- Safety issues (profanity, controversial topics, competitor mentions, off-brand imagery)
- Overall brand-safe score (1-10)
Respond in JSON only.',
        video_file,
        {},
        {
            'type': 'json',
            'schema': {
                'type': 'object',
                'properties': {
                    'brand_placement_quality': {
                        'type': 'string',
                        'enum': ['excellent', 'good', 'acceptable', 'poor', 'hidden']
                    },
                    'brand_placement_timing_seconds': {'type': 'array', 'items': {'type': 'number'}},
                    'messaging_alignment': {
                        'type': 'string',
                        'enum': ['fully_aligned', 'mostly_aligned', 'partially_aligned', 'misaligned']
                    },
                    'tone_assessment': {
                        'type': 'object',
                        'properties': {
                            'creator_tone':    {'type': 'string'},
                            'tone_brand_fit':  {'type': 'string', 'enum': ['excellent', 'good', 'fair', 'poor']},
                            'tone_notes':      {'type': 'string'}
                        },
                        'required': ['creator_tone', 'tone_brand_fit']
                    },
                    'disclosure_compliance': {
                        'type': 'object',
                        'properties': {
                            'disclosure_present': {'type': 'boolean'},
                            'disclosure_type':    {'type': 'string'},
                            'disclosure_timing':  {'type': 'string'},
                            'ftc_compliant':      {'type': 'boolean'}
                        },
                        'required': ['disclosure_present', 'ftc_compliant']
                    },
                    'safety_flags': {
                        'type': 'array',
                        'items': {
                            'type': 'object',
                            'properties': {
                                'flag_type': {
                                    'type': 'string',
                                    'enum': [
                                        'profanity', 'competitor_mention', 'controversial_topic',
                                        'off_brand_imagery', 'alcohol', 'violence',
                                        'sexual_content', 'political'
                                    ]
                                },
                                'severity':          {'type': 'string', 'enum': ['low', 'medium', 'high', 'critical']},
                                'description':       {'type': 'string'},
                                'timestamp_approx':  {'type': 'string'}
                            },
                            'required': ['flag_type', 'severity', 'description']
                        }
                    },
                    'brand_safety_score': {'type': 'number'},
                    'approval_recommendation': {
                        'type': 'string',
                        'enum': ['approve', 'approve_with_edits', 'reject', 'escalate']
                    },
                    'required_edits': {'type': 'array', 'items': {'type': 'string'}}
                },
                'required': [
                    'brand_placement_quality', 'messaging_alignment', 'tone_assessment',
                    'disclosure_compliance', 'safety_flags', 'brand_safety_score',
                    'approval_recommendation'
                ]
            }
        }
    ) AS compliance_json,
    CURRENT_TIMESTAMP() AS analyzed_at
FROM VIDEO_CATALOG;
