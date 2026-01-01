-- Core Tables

-- Rename old users to system_admins for clarity
-- Note: In a real migration we would rename, but here we drop/create.
DROP TABLE IF EXISTS system_admins CASCADE;
CREATE TABLE IF NOT EXISTS system_admins (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) DEFAULT 'user',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- THE CORE IDENTITY TABLE
DROP TABLE IF EXISTS users CASCADE;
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

CREATE TABLE IF NOT EXISTS features (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    enabled BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS checks (
    check_id VARCHAR(50) PRIMARY KEY,
    check_type VARCHAR(50) NOT NULL,
    input_payload JSONB NOT NULL,
    output_payload JSONB,
    status VARCHAR(20) DEFAULT 'PENDING',
    created_by VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS audit_logs (
    id SERIAL PRIMARY KEY,
    check_id VARCHAR(50) REFERENCES checks(check_id),
    action VARCHAR(50) NOT NULL,
    details JSONB,
    performed_by VARCHAR(50),
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Feature Tables (All linked to users)

-- Feature 1: Mobile to LPG
DROP TABLE IF EXISTS data_lpg_connections CASCADE;
CREATE TABLE IF NOT EXISTS data_lpg_connections (
    id SERIAL PRIMARY KEY,
    user_id INT REFERENCES users(id) ON DELETE CASCADE,
    consumer_id VARCHAR(50),
    mobile VARCHAR(15), -- Kept for redundancy/search, but largely handled by user_id
    name VARCHAR(100),
    address TEXT,
    status VARCHAR(20),
    provider VARCHAR(50),
    connection_type VARCHAR(50),
    distributor_code VARCHAR(50),
    distributor_name VARCHAR(100),
    distributor_contact VARCHAR(20)
);
CREATE INDEX idx_lpg_mobile ON data_lpg_connections(mobile);
CREATE INDEX idx_lpg_userid ON data_lpg_connections(user_id);

-- Feature 2: Mobile to Prefill (Credit Prefill)
-- Renamed to credit_profiles as per new architecture implication, but keeping table name similar to before if desired or changing.
-- Let's call it data_mobile_profiles to minimize code changes in repo structs for now, but add user_id.
DROP TABLE IF EXISTS data_mobile_profiles CASCADE;
CREATE TABLE IF NOT EXISTS data_mobile_profiles (
    id SERIAL PRIMARY KEY,
    user_id INT REFERENCES users(id) ON DELETE CASCADE,
    mobile VARCHAR(15) UNIQUE NOT NULL, -- Should match user.mobile
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    gender VARCHAR(10),
    dob DATE,
    pan VARCHAR(10),
    email VARCHAR(100),
    credit_score INT,
    alternate_mobiles JSONB, -- List of strings
    alternate_emails JSONB   -- List of strings
);
CREATE INDEX idx_mobile_profiles_mobile ON data_mobile_profiles(mobile);
CREATE INDEX idx_mobile_profiles_userid ON data_mobile_profiles(user_id);

DROP TABLE IF EXISTS data_addresses CASCADE;
CREATE TABLE IF NOT EXISTS data_addresses (
    id SERIAL PRIMARY KEY,
    user_id INT REFERENCES users(id) ON DELETE CASCADE,
    mobile_profile_id INT REFERENCES data_mobile_profiles(id), -- Optional link if we want to keep it
    address TEXT,
    city VARCHAR(50),
    state VARCHAR(50),
    pincode VARCHAR(10),
    reported_date DATE,
    category VARCHAR(50) -- e.g., "Official", "Home", "Other"
);
CREATE INDEX idx_addresses_userid ON data_addresses(user_id);

-- Feature 3: Mobile to Employment
DROP TABLE IF EXISTS data_employment_records CASCADE;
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
    status VARCHAR(50), -- e.g., "Active", "Exited"
    last_contribution_month VARCHAR(20)
);
CREATE INDEX idx_employment_mobile ON data_employment_records(mobile);
CREATE INDEX idx_employment_userid ON data_employment_records(user_id);

-- Feature 5: Mobile -> UPI -> IFSC
DROP TABLE IF EXISTS data_upi_accounts CASCADE;
CREATE TABLE IF NOT EXISTS data_upi_accounts (
    id SERIAL PRIMARY KEY,
    user_id INT REFERENCES users(id) ON DELETE CASCADE,
    mobile VARCHAR(15),
    upi_id VARCHAR(100),
    account_holder_name VARCHAR(100),
    account_type VARCHAR(20), -- e.g., "Savings"
    ifsc_code VARCHAR(20),
    bank_name VARCHAR(100),
    bank_address TEXT
);
CREATE INDEX idx_upi_mobile ON data_upi_accounts(mobile);
CREATE INDEX idx_upi_userid ON data_upi_accounts(user_id);

-- Feature 6: PAN to Mobile
DROP TABLE IF EXISTS data_pan_profiles CASCADE;
CREATE TABLE IF NOT EXISTS data_pan_profiles (
    id SERIAL PRIMARY KEY,
    user_id INT REFERENCES users(id) ON DELETE CASCADE,
    pan VARCHAR(10) UNIQUE NOT NULL,
    full_name VARCHAR(100),
    dob DATE,
    linked_mobile VARCHAR(15) -- For simplicity, could be one-to-many
);
CREATE INDEX idx_pan_profiles_pan ON data_pan_profiles(pan);
CREATE INDEX idx_pan_profiles_userid ON data_pan_profiles(user_id);
