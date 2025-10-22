-- Database setup script for Bookshelf API
-- PostgreSQL 12+

-- Create database (run this as postgres superuser)
CREATE DATABASE bookshelf;

-- Connect to the database
\c bookshelf;

-- The tables will be created automatically by Hibernate/JPA on first run
-- This script is provided for reference and manual setup if needed

-- Users table
CREATE TABLE IF NOT EXISTS users (
    id BIGSERIAL PRIMARY KEY,
    username VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(50) NOT NULL DEFAULT 'USER'
);

-- Books table
CREATE TABLE IF NOT EXISTS books (
    id BIGSERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    author VARCHAR(255) NOT NULL,
    user_id BIGINT NOT NULL,
    CONSTRAINT fk_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_books_user_id ON books(user_id);
CREATE INDEX IF NOT EXISTS idx_users_username ON users(username);

-- Sample data (optional - for testing)
-- Note: Password is 'password123' hashed with BCrypt
INSERT INTO users (username, password, role) VALUES 
('demo_user', '$2a$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5pXuxb7OLQBYW', 'USER');

INSERT INTO books (title, author, user_id) VALUES 
('The Great Gatsby', 'F. Scott Fitzgerald', 1),
('1984', 'George Orwell', 1),
('To Kill a Mockingbird', 'Harper Lee', 1);

-- Verify setup
SELECT 'Database setup complete!' AS status;
SELECT COUNT(*) AS user_count FROM users;
SELECT COUNT(*) AS book_count FROM books;
