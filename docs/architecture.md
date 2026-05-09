# Architecture

## Pipeline Overview

```
┌──────────────────────────────────────────────────────────────┐
│                    VIDEO / AUDIO FILES                        │
│         (Snowflake Internal Stage — SSE Encrypted)           │
└───────────────────────┬──────────────────────────────────────┘
                        │  TO_FILE()
                        ▼
┌──────────────────────────────────────────────────────────────┐
│                     MEDIA CATALOG                             │
│           VIDEO_CATALOG  │  AUDIO_CATALOG                    │
└───────────────────────┬──────────────────────────────────────┘
                        │  AI_COMPLETE(gemini-3.1-pro)
          ┌─────────────┼──────────────┬───────────────┐
          ▼             ▼              ▼               ▼
   BRAND_SENTIMENT  PRODUCT_TREND  COMPLIANCE   MODERATION
     _RESULTS        _RESULTS       _RESULTS      _RESULTS
   (Phase 3)        (Phase 4)      (Phase 5)     (Phase 6)
          │             │              │               │
          └─────────────┴──────────────┴───────────────┘
                        │  LEFT JOIN
                        ▼
              VIDEO_FULL_INTELLIGENCE
                    (Phase 8)
                        │  LATERAL FLATTEN
          ┌─────────────┼──────────────┬───────────────┐
          ▼             ▼              ▼               ▼
  V_BRAND_SENTIMENT  V_CONTENT   V_COMPLIANCE  V_TREND_
       _FLAT         _SAFETY      _DASHBOARD   DISCOVERY
                    _SUMMARY
                    (Phase 9 Views — BI-Ready)
                        │
                        ▼
              KPI Queries / BI Tools
               Tableau · Looker · Streamlit
```

## Audio Pipeline

```
AUDIO_CATALOG
     │  AI_TRANSCRIBE()
     ▼
AUDIO_TRANSCRIPTIONS
     │  AI_COMPLETE(claude-sonnet-4-6)
     ▼
AUDIO_BRAND_MENTIONS
```

## Task DAG (Incremental Processing)

```
REFRESH_VIDEO_CATALOG  (every 4 hours)
         │
    ┌────┴────────────────────────┐
    ▼                             ▼
PROCESS_BRAND_SENTIMENT   PROCESS_TREND_RESULTS
    ▼                             ▼
PROCESS_COMPLIANCE_RESULTS  PROCESS_MODERATION_RESULTS
```

## RBAC Model

```
SYSADMIN
   └── MEDIA_ADMIN  ← Full schema + tables + stages
           ├── MEDIA_ANALYST    ← Views only
           └── MEDIA_MODERATOR  ← Moderation table + view only
```

## Key Design Principles

**SQL-native AI** — Every AI call is a SQL expression. No Python, no external APIs, no data leaving Snowflake.

**Schema-enforced outputs** — Every `AI_COMPLETE` call includes a strict JSON schema, guaranteeing typed, parseable output with no regex.

**Incremental by design** — Tasks only process files not already in results tables, keeping costs predictable as volume grows.

**Separation of concerns** — Each analysis dimension lives in its own table. Views join them. No monolithic queries.

**Least-privilege access** — Roles map to job functions: analysts see views, moderators see safety data, admins control everything.
