-- Initial database setup
-- This file is executed when the PostgreSQL container starts for the first time

-- Create extensions if needed
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- You can add any initial database setup here
-- For example, creating additional databases or users

-- Example: Create a test database
-- CREATE DATABASE myapp_test OWNER postgres;