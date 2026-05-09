# Troubleshooting

## Common Errors

| Error | Cause | Fix |
|-------|-------|-----|
| `AI function _COMPLETE_WITH_PROMPT_HISTORY_LLM is not available for trial accounts.` | Trial accounts don't support multimodal AI functions | Upgrade to a paid Snowflake account |
| `SQL compilation error: Object 'BRAND_SENTIMENT_RESULTS' does not exist or not authorized.` | Phases run out of order | Execute phases sequentially: Phase 1 → 12 |
| `Directory '<stage>' is empty or does not exist` | No files uploaded yet | Upload at least one video before running Phase 2 |
| `TO_FILE: file not found` | Catalog out of sync after stage refresh | Re-run `CREATE OR REPLACE TABLE VIDEO_CATALOG` |
| `Model 'gemini-3.1-pro' not available in region` | Model not enabled in your Snowflake region | Check [supported regions](https://docs.snowflake.com/en/user-guide/snowflake-cortex/llm-functions) |
| `Warehouse suspended / not found` | Warehouse doesn't exist or is suspended | Run Phase 1 first; check `USE WAREHOUSE AI_MEDIA_WH` |

## Checking Model Availability in Your Region

```sql
SELECT *
FROM SNOWFLAKE.CORTEX.MODEL_REGISTRY
WHERE MODEL_NAME LIKE '%gemini%'
   OR MODEL_NAME LIKE '%claude%';
```

## Checking Stage Contents

```sql
-- List files in stage
LIST @MEDIA_INTELLIGENCE.BRAND_INSIGHTS.VIDEO_STAGE;

-- Refresh stage directory
ALTER STAGE MEDIA_INTELLIGENCE.BRAND_INSIGHTS.VIDEO_STAGE REFRESH;
```

## Rebuilding the Catalog After New Uploads

```sql
CREATE OR REPLACE TABLE VIDEO_CATALOG AS
SELECT
    TO_FILE('@VIDEO_STAGE', RELATIVE_PATH) AS video_file,
    RELATIVE_PATH                          AS file_path,
    SPLIT_PART(RELATIVE_PATH, '/', -1)     AS file_name,
    SIZE                                   AS file_size_bytes,
    LAST_MODIFIED                          AS ingested_at
FROM DIRECTORY(@VIDEO_STAGE);
```

## Monitoring Task Execution

```sql
SELECT *
FROM TABLE(INFORMATION_SCHEMA.TASK_HISTORY(
    SCHEDULED_TIME_RANGE_START => DATEADD('hour', -24, CURRENT_TIMESTAMP())
))
ORDER BY SCHEDULED_TIME DESC;
```

## Pausing All Tasks

```sql
ALTER TASK REFRESH_VIDEO_CATALOG       SUSPEND;
ALTER TASK PROCESS_BRAND_SENTIMENT     SUSPEND;
ALTER TASK PROCESS_TREND_RESULTS       SUSPEND;
ALTER TASK PROCESS_COMPLIANCE_RESULTS  SUSPEND;
ALTER TASK PROCESS_MODERATION_RESULTS  SUSPEND;
```
