-- Migration: 000002_seed_data
-- Description: Seed sample data for development and testing

-- System Admins
INSERT INTO system_admins (username, password_hash, role) VALUES ('admin', 'admin_hash_placeholder', 'admin') ON CONFLICT DO NOTHING;

-- Features
INSERT INTO features (name) VALUES 
('mobile_lpg'), ('mobile_prefill'), ('mobile_employment'), ('mobile_address'), ('mobile_upi'), ('pan_mobile')
ON CONFLICT DO NOTHING;

-- CORE USERS (Identities)
-- User 1: Amit Kumar (Full Data)
INSERT INTO users (mobile, pan, first_name, last_name, dob, email, gender)
VALUES ('9999999990', 'ABCDE1234F', 'Amit', 'Kumar', '1990-01-01', 'amit@example.com', 'Male')
ON CONFLICT (mobile) DO NOTHING;

-- User 2: Rahul Singh (Partial Data)
INSERT INTO users (mobile, pan, first_name, last_name)
VALUES ('8888888888', NULL, 'Rahul', 'Singh')
ON CONFLICT (mobile) DO NOTHING;

-- LPG
INSERT INTO data_lpg_connections (user_id, mobile, name, address, status, provider, connection_type, distributor_code, distributor_name, distributor_contact)
SELECT u.id, '9999999990', 'Amit Kumar', '123, MG Road, Bangalore', 'Active', 'Indane', 'Double Bottle', 'IND123', 'Bangalore Gas', '080-12345678'
FROM users u WHERE u.mobile = '9999999990'
ON CONFLICT DO NOTHING;

-- Mobile Profile (Credit Prefill)
INSERT INTO data_mobile_profiles (user_id, mobile, first_name, last_name, gender, dob, pan, email, credit_score, alternate_mobiles, alternate_emails)
SELECT u.id, '9999999990', 'Amit', 'Kumar', 'Male', '1990-01-01', 'ABCDE1234F', 'amit@example.com', 750, '["9999999991", "9999999992"]', '["amit.k@work.com"]'
FROM users u WHERE u.mobile = '9999999990'
ON CONFLICT (mobile) DO NOTHING;

-- Addresses for Mobile Profile
INSERT INTO data_addresses (user_id, mobile_profile_id, address, city, state, pincode, reported_date, category)
SELECT u.id, mp.id, '123, MG Road, Bangalore', 'Bangalore', 'Karnataka', '560001', '2023-01-01', 'Home'
FROM users u, data_mobile_profiles mp WHERE u.mobile = '9999999990' AND mp.mobile = '9999999990';

INSERT INTO data_addresses (user_id, mobile_profile_id, address, city, state, pincode, reported_date, category)
SELECT u.id, mp.id, 'Tech Park, Whitefield', 'Bangalore', 'Karnataka', '560066', '2023-06-01', 'Office'
FROM users u, data_mobile_profiles mp WHERE u.mobile = '9999999990' AND mp.mobile = '9999999990';

-- Employment
INSERT INTO data_employment_records (user_id, mobile, uan, member_name, employer_name, employer_code, establishment_id, date_of_joining, status, last_contribution_month)
SELECT u.id, '9999999990', '100100100100', 'Amit Kumar', 'Tech Solutions Pvt Ltd', 'TECH123', 'EST456', '2020-05-15', 'Active', '2023-12'
FROM users u WHERE u.mobile = '9999999990';

-- UPI
INSERT INTO data_upi_accounts (user_id, mobile, upi_id, account_holder_name, account_type, ifsc_code, bank_name, bank_address)
SELECT u.id, '9999999990', 'amit@upi', 'Amit Kumar', 'Savings', 'HDFC0001234', 'HDFC Bank', 'MG Road Branch'
FROM users u WHERE u.mobile = '9999999990';

INSERT INTO data_upi_accounts (user_id, mobile, upi_id, account_holder_name, account_type, ifsc_code, bank_name, bank_address)
SELECT u.id, '9999999990', 'amit.okax@upi', 'Amit Kumar', 'Savings', 'ICIC0001234', 'ICICI Bank', 'Koramangala Branch'
FROM users u WHERE u.mobile = '9999999990';

-- PAN Profile
INSERT INTO data_pan_profiles (user_id, pan, full_name, dob, linked_mobile)
SELECT u.id, 'ABCDE1234F', 'Amit Kumar', '1990-01-01', '9999999990'
FROM users u WHERE u.mobile = '9999999990'
ON CONFLICT (pan) DO NOTHING;
