# 🎬 Snowflake Multimodal Video & Audio Intelligence Pipeline

> A production-grade, SQL-native pipeline for analyzing marketing videos at scale using Snowflake Cortex AI — brand sentiment, product discovery, compliance monitoring, and content safety in 12 phases.

[![Snowflake](https://img.shields.io/badge/Snowflake-Cortex%20AI-29B5E8?style=flat&logo=snowflake&logoColor=white)](https://docs.snowflake.com/en/user-guide/snowflake-cortex/llm-functions)
[![Model](https://img.shields.io/badge/Model-gemini--3.1--pro-4285F4?style=flat&logo=google&logoColor=white)](https://docs.snowflake.com/en/user-guide/snowflake-cortex/llm-functions)
[![Model](https://img.shields.io/badge/Model-claude--sonnet--4--6-D97757?style=flat&logo=anthropic&logoColor=white)](https://docs.snowflake.com/en/user-guide/snowflake-cortex/llm-functions)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

---

## 📖 Full Article

This repository accompanies the Medium article:
**[Building a Production-Grade Multimodal Video & Audio Intelligence Pipeline with Snowflake Cortex AI](https://medium.com/@snowflakechronicles)**

---

## 🏗️ Architecture

```
Video/Audio Files
       │
       ▼
┌─────────────────┐
│  Snowflake Stage │  (SSE Encrypted)
│  VIDEO_STAGE     │
│  AUDIO_STAGE     │
└────────┬────────┘
         │ TO_FILE()
         ▼
┌─────────────────┐
│  Media Catalog   │  VIDEO_CATALOG / AUDIO_CATALOG
└────────┬────────┘
         │ AI_COMPLETE(gemini-3.1-pro)
         ▼
┌─────────────────────────────────────────────────┐
│              AI Analysis Tables                  │
│  BRAND_SENTIMENT_RESULTS  (Phase 3)              │
│  PRODUCT_TREND_RESULTS    (Phase 4)              │
│  COMPLIANCE_RESULTS       (Phase 5)              │
│  CONTENT_MODERATION_RESULTS (Phase 6)            │
│  AUDIO_TRANSCRIPTIONS     (Phase 7)              │
└────────┬────────────────────────────────────────┘
         │ LEFT JOIN
         ▼
┌─────────────────┐
│  Full Intelligence│  VIDEO_FULL_INTELLIGENCE (Phase 8)
└────────┬────────┘
         │ LATERAL FLATTEN
         ▼
┌─────────────────────────────────────────────────┐
│           Dashboard-Ready Views (Phase 9)         │
│  V_BRAND_SENTIMENT_FLAT                          │
│  V_CONTENT_SAFETY_SUMMARY                        │
│  V_COMPLIANCE_DASHBOARD                          │
│  V_TREND_DISCOVERY                               │
└─────────────────────────────────────────────────┘
```

---

## 🚀 Quick Start

### Prerequisites

- ✅ Paid Snowflake account (trial accounts do NOT support multimodal AI functions)
- ✅ `ACCOUNTADMIN` role or equivalent privileges
- ✅ Cortex AI enabled in your Snowflake region
- ✅ Access to `gemini-3.1-pro` model (verify in your region)

### One-Shot Setup

Run all phases sequentially using the master script:

```bash
# Clone the repo
git clone https://github.com/YOUR_USERNAME/snowflake-media-intelligence.git
cd snowflake-media-intelligence

# Run everything in order via SnowSQL
snowsql -a YOUR_ACCOUNT -u YOUR_USER -f scripts/run_all.sql
```

Or run phase by phase in Snowsight — see [docs/execution-order.md](docs/execution-order.md).

### Upload Test Videos

```bash
# Via SnowSQL
PUT file:///path/to/sample_ad.mp4 @MEDIA_INTELLIGENCE.BRAND_INSIGHTS.VIDEO_STAGE AUTO_COMPRESS=FALSE;
ALTER STAGE MEDIA_INTELLIGENCE.BRAND_INSIGHTS.VIDEO_STAGE REFRESH;
```

Or use Snowsight UI: **Data → MEDIA_INTELLIGENCE → BRAND_INSIGHTS → Stages → VIDEO_STAGE → Upload**

Free sample videos: [Pexels](https://www.pexels.com/search/videos/commercial/) · [Coverr](https://coverr.co) · [Mixkit](https://mixkit.co/free-stock-video/advertisement/)

### Smoke Test

```sql
SELECT
    file_name,
    AI_COMPLETE(
        'gemini-3.1-pro',
        'Describe this video in 2 sentences. What brand or product is featured?',
        video_file
    ) AS quick_test
FROM VIDEO_CATALOG
LIMIT 1;
```

---

## 📁 Repository Structure

```
snowflake-media-intelligence/
│
├── README.md                          ← You are here
├── LICENSE
├── .gitignore
│
├── sql/
│   ├── phases/
│   │   ├── 01_infrastructure_setup.sql
│   │   ├── 02_media_catalog.sql
│   │   ├── 03_brand_sentiment_analysis.sql
│   │   ├── 04_product_trend_discovery.sql
│   │   ├── 05_compliance_monitoring.sql
│   │   ├── 06_content_safety_moderation.sql
│   │   ├── 07_audio_transcription.sql
│   │   └── 08_combined_intelligence.sql
│   │
│   ├── views/
│   │   └── 09_dashboard_views.sql
│   │
│   ├── kpi_queries/
│   │   └── 10_kpi_queries.sql
│   │
│   ├── tasks/
│   │   └── 11_incremental_tasks.sql
│   │
│   └── access_control/
│       └── 12_rbac.sql
│
├── scripts/
│   └── run_all.sql                    ← One-shot execution script
│
└── docs/
    ├── execution-order.md
    ├── troubleshooting.md
    └── architecture.md
```

---

## 📋 Pipeline Phases

| Phase | File | Description |
|-------|------|-------------|
| 1 | `01_infrastructure_setup.sql` | Database, schema, warehouse, encrypted stages |
| 2 | `02_media_catalog.sql` | Video & audio file registry with `TO_FILE()` references |
| 3 | `03_brand_sentiment_analysis.sql` | Brand detection, sentiment scoring, competitive positioning |
| 4 | `04_product_trend_discovery.sql` | Product identification, trend detection, campaign scoring |
| 5 | `05_compliance_monitoring.sql` | FTC disclosure checks, brand safety scoring, approval workflow |
| 6 | `06_content_safety_moderation.sql` | 9-dimension safety classification, platform suitability |
| 7 | `07_audio_transcription.sql` | `AI_TRANSCRIBE` + brand mention extraction via `claude-sonnet-4-6` |
| 8 | `08_combined_intelligence.sql` | Full JOIN of all analysis dimensions per video |
| 9 | `09_dashboard_views.sql` | `LATERAL FLATTEN` views for BI tools |
| 10 | `10_kpi_queries.sql` | Ready-to-run operational reporting queries |
| 11 | `11_incremental_tasks.sql` | Scheduled Task DAG for automated incremental processing |
| 12 | `12_rbac.sql` | Least-privilege roles: ANALYST / MODERATOR / ADMIN |

---

## ⚙️ Models Used

| Model | Provider | Purpose | Input Type |
|-------|----------|---------|------------|
| `gemini-3.1-pro` | Google (via Snowflake Cortex) | Brand analysis, trend detection, compliance, moderation | Video, Audio |
| `claude-sonnet-4-6` | Anthropic (via Snowflake Cortex) | Audio transcript brand analysis | Text |

> ⚠️ Model availability varies by Snowflake region. Verify at: [Snowflake Cortex LLM Functions Docs](https://docs.snowflake.com/en/user-guide/snowflake-cortex/llm-functions)

---

## 📐 Supported File Formats

| Type | Formats |
|------|---------|
| Video | `.mp4` `.mpeg` `.mov` `.avi` `.flv` `.mpg` `.webm` `.wmv` `.3gpp` |
| Audio | `.wav` `.mp3` `.aiff` `.aac` `.ogg` `.flac` `.m4a` `.mp4` `.pcm` `.webm` |

**Limits:** 100MB combined per request · Max 10 video + 10 audio files per prompt

---

## ⚠️ Disclaimer

This repository and accompanying article reflect personal experimentation with Snowflake Cortex AI capabilities. All SQL has been validated against a paid Snowflake account with Cortex AI enabled.

- **Trial accounts:** `AI_COMPLETE` with video/audio inputs via `TO_FILE` is **not supported**. You will receive: `"AI function _COMPLETE_WITH_PROMPT_HISTORY_LLM is not available for trial accounts."`
- **Model availability** may change by region — always verify against official Snowflake documentation.
- The views expressed are personal and do not represent the official position of Snowflake Inc.

---

## 🤝 Contributing

PRs welcome! If you extend the pipeline with additional analysis dimensions (emotion detection, scene classification, OCR, etc.), please open a PR with:
- The new SQL phase file
- Updated `run_all.sql`
- Updated `README.md` phase table

---

## 📄 License

MIT License — see [LICENSE](LICENSE) for details.

---

## 👏 Found this useful?

- ⭐ **Star this repo** if it saved you time
- 🔗 **Share** with your data engineering team
- 💬 **Open an issue** if you hit a bug or want to request a new analysis dimension
- 📖 **Read the full article** on [Medium](https://medium.com/@snowflakechronicles)

---

*Built with ❤️ using Snowflake Cortex AI · `gemini-3.1-pro` · `claude-sonnet-4-6`*
