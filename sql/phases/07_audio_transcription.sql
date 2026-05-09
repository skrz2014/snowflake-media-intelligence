-- ============================================================
-- PHASE 7: Audio Transcription & Brand Mention Extraction
-- Snowflake Multimodal Video & Audio Intelligence Pipeline
-- ============================================================
-- Depends on: Phase 2 (AUDIO_CATALOG must exist and be populated)
-- Models:
--   AI_TRANSCRIBE  → transcription (built-in Cortex function)
--   claude-sonnet-4-6 → brand mention analysis on transcript text
-- Output:
--   AUDIO_TRANSCRIPTIONS  — raw transcript per audio file
--   AUDIO_BRAND_MENTIONS  — brand mentions, sentiment, organic vs paid
-- ============================================================

USE SCHEMA MEDIA_INTELLIGENCE.BRAND_INSIGHTS;
USE WAREHOUSE AI_MEDIA_WH;

-- ============================================================
-- Step 1: Transcribe audio files
-- ============================================================
CREATE OR REPLACE TABLE AUDIO_TRANSCRIPTIONS AS
SELECT
    file_path,
    file_name,
    AI_TRANSCRIBE(audio_file) AS transcription_result,
    CURRENT_TIMESTAMP()       AS transcribed_at
FROM AUDIO_CATALOG;

-- ============================================================
-- Step 2: Extract brand mentions from transcripts
-- Uses claude-sonnet-4-6 for text-based analysis
-- ============================================================
CREATE OR REPLACE TABLE AUDIO_BRAND_MENTIONS AS
SELECT
    t.file_path,
    t.file_name,
    AI_COMPLETE(
        'claude-sonnet-4-6',
        PROMPT(
            'You are a brand intelligence analyst. Analyze this transcript for brand mentions,
sentiment, and marketing insights.

Transcript:
{0}

Extract all brand mentions with context, sentiment, and whether the mention is organic or paid.
Respond in JSON only.',
            TO_VARCHAR(t.transcription_result:text)
        )
    ) AS brand_analysis,
    t.transcribed_at
FROM AUDIO_TRANSCRIPTIONS t;

-- ============================================================
-- Optional: Transcribe video audio tracks as well
-- ============================================================
CREATE OR REPLACE TABLE VIDEO_TRANSCRIPTIONS AS
SELECT
    file_path,
    file_name,
    AI_TRANSCRIBE(video_file) AS transcription_result,
    CURRENT_TIMESTAMP()       AS transcribed_at
FROM VIDEO_CATALOG;
