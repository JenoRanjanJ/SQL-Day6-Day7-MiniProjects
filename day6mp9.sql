-- Create and use new database
CREATE DATABASE IF NOT EXISTS movie_streaming_db;
USE movie_streaming_db;

-- Drop tables if already exist (for clean re-run)
DROP TABLE IF EXISTS monthly_engagement;
DROP TABLE IF EXISTS watch_history;
DROP TABLE IF EXISTS subscriptions;
DROP TABLE IF EXISTS movies;
DROP TABLE IF EXISTS genres;
DROP TABLE IF EXISTS users;

-- 1. Create normalized tables

CREATE TABLE users (
    user_id INT PRIMARY KEY,
    full_name VARCHAR(100),
    email VARCHAR(100),
    join_date DATE
);

CREATE TABLE genres (
    genre_id INT PRIMARY KEY,
    genre_name VARCHAR(50)
);

CREATE TABLE movies (
    movie_id INT PRIMARY KEY,
    title VARCHAR(100),
    genre_id INT,
    release_date DATE,
    duration_minutes INT,
    FOREIGN KEY (genre_id) REFERENCES genres(genre_id)
);

CREATE TABLE subscriptions (
    subscription_id INT PRIMARY KEY,
    user_id INT,
    plan_type VARCHAR(50),
    start_date DATE,
    end_date DATE,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE watch_history (
    watch_id INT PRIMARY KEY,
    user_id INT,
    movie_id INT,
    watch_date DATE,
    watch_time_minutes INT,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (movie_id) REFERENCES movies(movie_id)
);

-- 2. Insert sample data

INSERT INTO users VALUES 
(1, 'Anika Sharma', 'anika@example.com', '2024-01-10'),
(2, 'Rahul Verma', 'rahul@example.com', '2024-02-05'),
(3, 'Priya Nair', 'priya@example.com', '2024-03-20');

INSERT INTO genres VALUES 
(1, 'Action'),
(2, 'Comedy'),
(3, 'Drama');

INSERT INTO movies VALUES 
(1, 'Edge of War', 1, '2024-01-15', 120),
(2, 'Laugh Riot', 2, '2024-02-01', 90),
(3, 'Tears of Time', 3, '2024-03-05', 110),
(4, 'Battlefield Earth', 1, '2024-04-01', 135);

INSERT INTO subscriptions VALUES 
(1, 1, 'Premium', '2024-01-10', '2025-01-09'),
(2, 2, 'Standard', '2024-02-05', '2025-02-04'),
(3, 3, 'Basic', '2024-03-20', '2025-03-19');

INSERT INTO watch_history VALUES 
(1, 1, 1, '2024-06-01', 120),
(2, 1, 2, '2024-06-03', 90),
(3, 2, 1, '2024-06-02', 110),
(4, 2, 3, '2024-06-04', 100),
(5, 3, 4, '2024-06-05', 135),
(6, 1, 3, '2024-06-06', 105),
(7, 1, 4, '2024-06-07', 130);

-- 3. Create indexes

CREATE INDEX idx_movie_id ON watch_history(movie_id);
CREATE INDEX idx_user_id ON watch_history(user_id);
CREATE INDEX idx_watch_date ON watch_history(watch_date);

-- 4. EXPLAIN to optimize total watch time per user

EXPLAIN
SELECT 
    u.full_name,
    SUM(w.watch_time_minutes) AS total_watch_time
FROM watch_history w
JOIN users u ON w.user_id = u.user_id
GROUP BY u.user_id;

-- 5. Subquery: Users watching the most movies in a week

SELECT 
    user_id,
    COUNT(*) AS movies_watched
FROM watch_history
WHERE watch_date BETWEEN '2024-06-01' AND '2024-06-07'
GROUP BY user_id
ORDER BY movies_watched DESC
LIMIT 1;

-- 6. Denormalized monthly user engagement report

CREATE TABLE monthly_engagement (
    user_id INT,
    month_year VARCHAR(7),
    total_watch_time INT,
    movies_watched INT
);

-- Populate monthly engagement

INSERT INTO monthly_engagement (user_id, month_year, total_watch_time, movies_watched)
SELECT 
    user_id,
    DATE_FORMAT(watch_date, '%Y-%m') AS month_year,
    SUM(watch_time_minutes),
    COUNT(*) AS movies_watched
FROM watch_history
GROUP BY user_id, month_year;

-- 7. LIMIT: Top 10 most-watched movies

SELECT 
    m.movie_id,
    m.title,
    COUNT(w.watch_id) AS watch_count
FROM watch_history w
JOIN movies m ON w.movie_id = m.movie_id
GROUP BY m.movie_id
ORDER BY watch_count DESC
LIMIT 10;
