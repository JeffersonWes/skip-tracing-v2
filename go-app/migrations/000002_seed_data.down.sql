-- Migration: 000002_seed_data (DOWN)
-- Description: Remove seed data

DELETE FROM data_pan_profiles WHERE pan = 'ABCDE1234F';
DELETE FROM data_upi_accounts WHERE mobile = '9999999990';
DELETE FROM data_employment_records WHERE mobile = '9999999990';
DELETE FROM data_addresses WHERE user_id IN (SELECT id FROM users WHERE mobile IN ('9999999990', '8888888888'));
DELETE FROM data_mobile_profiles WHERE mobile = '9999999990';
DELETE FROM data_lpg_connections WHERE mobile = '9999999990';
DELETE FROM users WHERE mobile IN ('9999999990', '8888888888');
DELETE FROM features WHERE name IN ('mobile_lpg', 'mobile_prefill', 'mobile_employment', 'mobile_address', 'mobile_upi', 'pan_mobile');
DELETE FROM system_admins WHERE username = 'admin';
