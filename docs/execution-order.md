# Execution Order

All phases must be run **sequentially**. Each phase depends on objects created in prior phases.

## Order

| Step | File | Must Complete Before |
|------|------|----------------------|
| 1 | `sql/phases/01_infrastructure_setup.sql` | Everything |
| 2 | `sql/phases/02_media_catalog.sql` | Phases 3–8 |
| 3 | `sql/phases/03_brand_sentiment_analysis.sql` | Phase 8, 9 |
| 4 | `sql/phases/04_product_trend_discovery.sql` | Phase 8, 9 |
| 5 | `sql/phases/05_compliance_monitoring.sql` | Phase 8, 9 |
| 6 | `sql/phases/06_content_safety_moderation.sql` | Phase 8, 9 |
| 7 | `sql/phases/07_audio_transcription.sql` | Phase 8 |
| 8 | `sql/phases/08_combined_intelligence.sql` | Optional reporting |
| 9 | `sql/views/09_dashboard_views.sql` | Phase 10 |
| 10 | `sql/kpi_queries/10_kpi_queries.sql` | Run manually as needed |
| 11 | `sql/tasks/11_incremental_tasks.sql` | Production automation |
| 12 | `sql/access_control/12_rbac.sql` | Team access |

## Running in Snowsight

1. Open a new worksheet in Snowsight
2. Copy and paste each `.sql` file in order
3. Run the full worksheet before moving to the next phase

## Running via SnowSQL (One-Shot)

```bash
snowsql -a YOUR_ACCOUNT -u YOUR_USER -f scripts/run_all.sql
```

## Important: Upload Files First

Before running Phase 2, upload at least one video:

```bash
PUT file:///path/to/sample_ad.mp4 @MEDIA_INTELLIGENCE.BRAND_INSIGHTS.VIDEO_STAGE AUTO_COMPRESS=FALSE;
ALTER STAGE MEDIA_INTELLIGENCE.BRAND_INSIGHTS.VIDEO_STAGE REFRESH;
```
