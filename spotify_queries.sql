-- ============================================
-- SPOTIFY SQL ANALYSIS QUERIES
-- ============================================

-- 1. Overview statistics
SELECT COUNT(*) as total_tracks,
       COUNT(DISTINCT genre) as distinct_genres,
       COUNT(DISTINCT artists) as distinct_artists
FROM tracks;

-- 2. Average, min, max popularity per genre
SELECT genre,
       ROUND(AVG(popularity),2) as avg_popularity,
       MIN(popularity) as min_popularity,
       MAX(popularity) as max_popularity,
       COUNT(*) as track_count
FROM tracks
GROUP BY genre
ORDER BY avg_popularity DESC;

-- 3. Top 10 genres by average popularity
SELECT genre, ROUND(AVG(popularity),2) as avg_popularity
FROM tracks
GROUP BY genre
ORDER BY avg_popularity DESC
LIMIT 10;

-- 4. Genre with highest explicit tracks
SELECT genre, SUM(CASE WHEN explicit=1 THEN 1 ELSE 0 END) as explicit_count
FROM tracks
GROUP BY genre
ORDER BY explicit_count DESC
LIMIT 10;

-- 5. Top 10 artists by track count
SELECT artists, COUNT(*) as track_count
FROM tracks
GROUP BY artists
ORDER BY track_count DESC
LIMIT 10;

-- 6. Artists in multiple genres
SELECT artists,
       COUNT(DISTINCT genre) as genre_count,
       GROUP_CONCAT(DISTINCT genre) as genres
FROM tracks
GROUP BY artists
HAVING genre_count > 1
ORDER BY genre_count DESC;

-- 7. WINDOW FUNCTION: Rank tracks within each genre by popularity
SELECT name, genre, artists, popularity,
       RANK() OVER (PARTITION BY genre ORDER BY popularity DESC) as rank_in_genre
FROM tracks
ORDER BY genre, rank_in_genre;

-- 8. WINDOW FUNCTION: Running total of tracks ordered by popularity
SELECT name, popularity,
       COUNT(*) OVER (ORDER BY popularity ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) as running_count
FROM tracks
ORDER BY popularity;

-- 9. Tracks with popularity > 2 std deviations above genre mean
WITH genre_stats AS (
    SELECT genre,
           AVG(popularity) as mean_pop,
           SQRT(AVG(popularity*popularity) - AVG(popularity)*AVG(popularity)) as std_pop
    FROM tracks GROUP BY genre
)
SELECT t.name, t.genre, t.artists, t.popularity,
       ROUND((t.popularity - gs.mean_pop) / MAX(1, gs.std_pop), 2) as z_score
FROM tracks t
JOIN genre_stats gs ON t.genre = gs.genre
WHERE (t.popularity - gs.mean_pop) / MAX(1, gs.std_pop) > 2
ORDER BY z_score DESC;
