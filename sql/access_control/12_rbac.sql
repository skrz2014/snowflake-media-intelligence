-- ============================================================
-- PHASE 12: Access Control (Least-Privilege RBAC Model)
-- Snowflake Multimodal Video & Audio Intelligence Pipeline
-- ============================================================
-- Role Hierarchy:
--
--   SYSADMIN
--       └── MEDIA_ADMIN  (full schema control)
--               ├── MEDIA_ANALYST   (views only)
--               └── MEDIA_MODERATOR (safety table + view only)
--
-- Role Responsibilities:
--   MEDIA_ANALYST   — BI/dashboard users; reads flattened views only
--   MEDIA_MODERATOR — Trust & safety team; reads moderation tables + views
--   MEDIA_ADMIN     — Data engineers; full schema access
-- ============================================================

USE ROLE ACCOUNTADMIN;
USE SCHEMA MEDIA_INTELLIGENCE.BRAND_INSIGHTS;

-- ============================================================
-- Create roles
-- ============================================================
CREATE ROLE IF NOT EXISTS MEDIA_ANALYST;
CREATE ROLE IF NOT EXISTS MEDIA_MODERATOR;
CREATE ROLE IF NOT EXISTS MEDIA_ADMIN;

-- ============================================================
-- Warehouse access for all roles
-- ============================================================
GRANT USAGE ON WAREHOUSE AI_MEDIA_WH TO ROLE MEDIA_ANALYST;
GRANT USAGE ON WAREHOUSE AI_MEDIA_WH TO ROLE MEDIA_MODERATOR;
GRANT USAGE ON WAREHOUSE AI_MEDIA_WH TO ROLE MEDIA_ADMIN;

-- ============================================================
-- MEDIA_ANALYST: views only (no access to raw AI output tables)
-- ============================================================
GRANT USAGE ON DATABASE MEDIA_INTELLIGENCE            TO ROLE MEDIA_ANALYST;
GRANT USAGE ON SCHEMA   MEDIA_INTELLIGENCE.BRAND_INSIGHTS TO ROLE MEDIA_ANALYST;
GRANT SELECT ON ALL VIEWS IN SCHEMA MEDIA_INTELLIGENCE.BRAND_INSIGHTS TO ROLE MEDIA_ANALYST;

-- Ensure future views are also accessible
GRANT SELECT ON FUTURE VIEWS IN SCHEMA MEDIA_INTELLIGENCE.BRAND_INSIGHTS TO ROLE MEDIA_ANALYST;

-- ============================================================
-- MEDIA_MODERATOR: content safety table + summary view only
-- ============================================================
GRANT USAGE ON DATABASE MEDIA_INTELLIGENCE            TO ROLE MEDIA_MODERATOR;
GRANT USAGE ON SCHEMA   MEDIA_INTELLIGENCE.BRAND_INSIGHTS TO ROLE MEDIA_MODERATOR;
GRANT SELECT ON TABLE   CONTENT_MODERATION_RESULTS    TO ROLE MEDIA_MODERATOR;
GRANT SELECT ON VIEW    V_CONTENT_SAFETY_SUMMARY       TO ROLE MEDIA_MODERATOR;

-- ============================================================
-- MEDIA_ADMIN: inherits analyst + moderator, plus full schema
-- ============================================================
GRANT ROLE MEDIA_ANALYST   TO ROLE MEDIA_ADMIN;
GRANT ROLE MEDIA_MODERATOR TO ROLE MEDIA_ADMIN;
GRANT ALL  ON SCHEMA MEDIA_INTELLIGENCE.BRAND_INSIGHTS TO ROLE MEDIA_ADMIN;
GRANT ALL  ON ALL TABLES IN SCHEMA MEDIA_INTELLIGENCE.BRAND_INSIGHTS TO ROLE MEDIA_ADMIN;
GRANT ALL  ON ALL STAGES IN SCHEMA MEDIA_INTELLIGENCE.BRAND_INSIGHTS TO ROLE MEDIA_ADMIN;

-- Roll admin up to SYSADMIN
GRANT ROLE MEDIA_ADMIN TO ROLE SYSADMIN;

-- ============================================================
-- Assign roles to users (replace with actual usernames)
-- ============================================================
-- GRANT ROLE MEDIA_ANALYST   TO USER analyst_user;
-- GRANT ROLE MEDIA_MODERATOR TO USER moderator_user;
-- GRANT ROLE MEDIA_ADMIN     TO USER admin_user;

-- ============================================================
-- Verify role grants
-- ============================================================
SHOW GRANTS TO ROLE MEDIA_ANALYST;
SHOW GRANTS TO ROLE MEDIA_MODERATOR;
SHOW GRANTS TO ROLE MEDIA_ADMIN;
