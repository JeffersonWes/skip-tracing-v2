-- Migration: 000003_add_skip_tracing
-- Description: Create table for Skip Tracing API feature

-- Feature 7: Skip Tracing (Mobile to comprehensive data)
CREATE TABLE IF NOT EXISTS data_skip_tracing (
    id SERIAL PRIMARY KEY,
    user_id INT REFERENCES users(id) ON DELETE CASCADE,
    current_address TEXT,
    previous_address TEXT,
    court_record VARCHAR(255),
    employment_history TEXT,
    phone_numbers JSONB,
    ecommerce_platforms JSONB,
    ecommerce_delivery_address TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_skip_tracing_userid ON data_skip_tracing(user_id);

-- Add skip_tracing to features registry
INSERT INTO features (name, description) VALUES ('mobile_skip_tracing', 'Skip Tracing API - Mobile to comprehensive data')
ON CONFLICT (name) DO NOTHING;

-- Seed sample data for user with mobile 9999999990
INSERT INTO data_skip_tracing (user_id, current_address, previous_address, court_record, employment_history, phone_numbers, ecommerce_platforms, ecommerce_delivery_address)
SELECT u.id,
    '123 MG Road, Bengaluru, Karnataka 560001',
    '45 Nehru Street, Chennai, Tamil Nadu 500081',
    'No Record Found',
    'IGT Interglobe Technologies 4 others details',
    '["+91 87864539XX", "+91 82454539XX"]',
    '["Amazon", "Flipkart"]',
    '101 MG Road, Bengaluru, Karnataka - 560001'
FROM users u WHERE u.mobile = '9999999990';
