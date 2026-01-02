-- Migration: 000001_initial_schema (DOWN)
-- Description: Rollback all core tables

-- Drop feature tables first (due to foreign key constraints)
DROP TABLE IF EXISTS data_pan_profiles CASCADE;
DROP TABLE IF EXISTS data_upi_accounts CASCADE;
DROP TABLE IF EXISTS data_employment_records CASCADE;
DROP TABLE IF EXISTS data_addresses CASCADE;
DROP TABLE IF EXISTS data_mobile_profiles CASCADE;
DROP TABLE IF EXISTS data_lpg_connections CASCADE;

-- Drop core tables
DROP TABLE IF EXISTS audit_logs CASCADE;
DROP TABLE IF EXISTS checks CASCADE;
DROP TABLE IF EXISTS features CASCADE;
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS system_admins CASCADE;
