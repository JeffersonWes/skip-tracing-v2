-- Migration: 000003_add_skip_tracing (DOWN)
-- Description: Remove Skip Tracing table

DROP TABLE IF EXISTS data_skip_tracing;
DELETE FROM features WHERE name = 'mobile_skip_tracing';
