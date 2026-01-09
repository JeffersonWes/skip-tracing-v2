-- Social Handles Lookup table
CREATE TABLE IF NOT EXISTS data_social_handles (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    dob DATE,
    location VARCHAR(255),
    number VARCHAR(20),
    email VARCHAR(255),
    facebook VARCHAR(255),
    instagram VARCHAR(255),
    linkedin VARCHAR(255),
    twitter VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_social_handles_user_id ON data_social_handles(user_id);
CREATE INDEX idx_social_handles_name ON data_social_handles(name);
CREATE INDEX idx_social_handles_email ON data_social_handles(email);

-- Add feature entry
INSERT INTO features (name, description, enabled) 
VALUES ('social_handles', 'Social Handles Lookup', true)
ON CONFLICT DO NOTHING;

-- Seed data for testing
INSERT INTO data_social_handles (user_id, name, dob, location, number, email, facebook, instagram, linkedin, twitter)
SELECT id, 'Amit Kumar', '1990-01-01', 'Bengaluru, Karnataka', '9999999990', 'amit@example.com',
    'https://facebook.com/amitkumar', '@amit_kumar', 'https://linkedin.com/in/amitkumar', '@amit_k'
FROM users WHERE mobile = '9999999990'
ON CONFLICT DO NOTHING;
