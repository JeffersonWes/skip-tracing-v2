-- Migration: 000001_initial_schema
-- Description: Create all core tables for Skip-Tracing V2

-- =============================================================================
-- Core Tables
-- =============================================================================

-- System Admins (for admin authentication)
CREATE TABLE IF NOT EXISTS system_admins (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) DEFAULT 'user',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Core Identity Table (Users)
CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    mobile VARCHAR(15) UNIQUE NOT NULL,
    pan VARCHAR(10),
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    dob DATE,
    email VARCHAR(255),
    gender VARCHAR(10),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Features Registry
CREATE TABLE IF NOT EXISTS features (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    enabled BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Generic Check Engine
CREATE TABLE IF NOT EXISTS checks (
    check_id VARCHAR(50) PRIMARY KEY,
    check_type VARCHAR(50) NOT NULL,
    input_payload JSONB NOT NULL,
    output_payload JSONB,
    status VARCHAR(20) DEFAULT 'PENDING',
    created_by VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Audit Logs
CREATE TABLE IF NOT EXISTS audit_logs (
    id SERIAL PRIMARY KEY,
    check_id VARCHAR(50) REFERENCES checks(check_id),
    action VARCHAR(50) NOT NULL,
    details JSONB,
    performed_by VARCHAR(50),
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =============================================================================
-- Feature Tables (All linked to users)
-- =============================================================================

-- Feature 1: Mobile to LPG
CREATE TABLE IF NOT EXISTS data_lpg_connections (
    id SERIAL PRIMARY KEY,
    user_id INT REFERENCES users(id) ON DELETE CASCADE,
    consumer_id VARCHAR(50),
    mobile VARCHAR(15),
    name VARCHAR(100),
    address TEXT,
    status VARCHAR(20),
    provider VARCHAR(50),
    connection_type VARCHAR(50),
    distributor_code VARCHAR(50),
    distributor_name VARCHAR(100),
    distributor_contact VARCHAR(20)
);
CREATE INDEX IF NOT EXISTS idx_lpg_mobile ON data_lpg_connections(mobile);
CREATE INDEX IF NOT EXISTS idx_lpg_userid ON data_lpg_connections(user_id);

-- Feature 2: Mobile to Prefill (Credit Prefill)
CREATE TABLE IF NOT EXISTS data_mobile_profiles (
    id SERIAL PRIMARY KEY,
    user_id INT REFERENCES users(id) ON DELETE CASCADE,
    mobile VARCHAR(15) UNIQUE NOT NULL,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    gender VARCHAR(10),
    dob DATE,
    pan VARCHAR(10),
    email VARCHAR(100),
    credit_score INT,
    alternate_mobiles JSONB,
    alternate_emails JSONB
);
CREATE INDEX IF NOT EXISTS idx_mobile_profiles_mobile ON data_mobile_profiles(mobile);
CREATE INDEX IF NOT EXISTS idx_mobile_profiles_userid ON data_mobile_profiles(user_id);

-- Addresses Table
CREATE TABLE IF NOT EXISTS data_addresses (
    id SERIAL PRIMARY KEY,
    user_id INT REFERENCES users(id) ON DELETE CASCADE,
    mobile_profile_id INT REFERENCES data_mobile_profiles(id),
    address TEXT,
    city VARCHAR(50),
    state VARCHAR(50),
    pincode VARCHAR(10),
    reported_date DATE,
    category VARCHAR(50)
);
CREATE INDEX IF NOT EXISTS idx_addresses_userid ON data_addresses(user_id);

-- Feature 3: Mobile to Employment
CREATE TABLE IF NOT EXISTS data_employment_records (
    id SERIAL PRIMARY KEY,
    user_id INT REFERENCES users(id) ON DELETE CASCADE,
    mobile VARCHAR(15),
    uan VARCHAR(20),
    member_name VARCHAR(100),
    employer_name VARCHAR(100),
    employer_code VARCHAR(50),
    establishment_id VARCHAR(50),
    date_of_joining DATE,
    status VARCHAR(50),
    last_contribution_month VARCHAR(20)
);
CREATE INDEX IF NOT EXISTS idx_employment_mobile ON data_employment_records(mobile);
CREATE INDEX IF NOT EXISTS idx_employment_userid ON data_employment_records(user_id);

-- Feature 5: Mobile -> UPI -> IFSC
CREATE TABLE IF NOT EXISTS data_upi_accounts (
    id SERIAL PRIMARY KEY,
    user_id INT REFERENCES users(id) ON DELETE CASCADE,
    mobile VARCHAR(15),
    upi_id VARCHAR(100),
    account_holder_name VARCHAR(100),
    account_type VARCHAR(20),
    ifsc_code VARCHAR(20),
    bank_name VARCHAR(100),
    bank_address TEXT
);
CREATE INDEX IF NOT EXISTS idx_upi_mobile ON data_upi_accounts(mobile);
CREATE INDEX IF NOT EXISTS idx_upi_userid ON data_upi_accounts(user_id);

-- Feature 6: PAN to Mobile
CREATE TABLE IF NOT EXISTS data_pan_profiles (
    id SERIAL PRIMARY KEY,
    user_id INT REFERENCES users(id) ON DELETE CASCADE,
    pan VARCHAR(10) UNIQUE NOT NULL,
    full_name VARCHAR(100),
    dob DATE,
    linked_mobile VARCHAR(15)
);
CREATE INDEX IF NOT EXISTS idx_pan_profiles_pan ON data_pan_profiles(pan);
CREATE INDEX IF NOT EXISTS idx_pan_profiles_userid ON data_pan_profiles(user_id);
