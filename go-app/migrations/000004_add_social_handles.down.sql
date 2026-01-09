-- Rollback social handles
DROP TABLE IF EXISTS data_social_handles;

DELETE FROM features WHERE name = 'social_handles';
