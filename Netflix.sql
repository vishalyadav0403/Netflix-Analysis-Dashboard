--Create raw staging table
CREATE TABLE netflix (
    show_id VARCHAR(20) PRIMARY KEY,       
    type VARCHAR(20),                      
    title VARCHAR(255),                    
    director VARCHAR(255),                 
    country VARCHAR(100),                  
    date_added DATE,                       
    release_year INT,                      
    rating VARCHAR(10),                    
    duration VARCHAR(20),                  
    listed_in TEXT                         
);

--Load CSV
COPY netflix
FROM 'D:\C DATA\Desktop\intership notes\Netflix\netflix1.csv'
WITH (FORMAT CSV, HEADER TRUE);

--Create cleaned table
CREATE TABLE netflix_data AS
SELECT
    show_id,
    type,
    title,
    COALESCE(NULLIF(director, ''), 'Unknown') AS director,
    COALESCE(NULLIF(country, ''), 'Unknown') AS country,
    TO_DATE(date_added, 'MM/DD/YYYY') AS date_added,
    release_year,
    rating,
    duration,
    listed_in
FROM netflix;

--Add primary key
ALTER TABLE netflix_data
ADD CONSTRAINT netflix_data_show_id_pk PRIMARY KEY (show_id);

--Remove duplicates
DELETE FROM netflix_data
WHERE ctid NOT IN (
    SELECT MIN(ctid)
    FROM netflix_data
    GROUP BY show_id
);

--Split duration into value and unit
ALTER TABLE netflix_data
ADD COLUMN duration_value INT,
ADD COLUMN duration_unit TEXT;

UPDATE netflix_data
SET
    duration_value = CAST(SUBSTRING(duration FROM '^\d+') AS INT),
    duration_unit = LOWER(TRIM(SUBSTRING(duration FROM '[a-zA-Z]+$')));

--Genre Normalization

-- TEMP table to split genres
CREATE TEMP TABLE temp_genres_split (
    show_id TEXT,
    genre TEXT
);

-- Split and insert
INSERT INTO temp_genres_split (show_id, genre)
SELECT
    show_id,
    TRIM(UNNEST(STRING_TO_ARRAY(listed_in, ',')))
FROM netflix_data;

-- Create genres table
CREATE TABLE genres (
    genre_id SERIAL PRIMARY KEY,
    genre_name TEXT UNIQUE NOT NULL
);

INSERT INTO genres (genre_name)
SELECT DISTINCT genre FROM temp_genres_split;

-- Create mapping table
CREATE TABLE netflix_content_genres (
    show_id TEXT REFERENCES netflix_data(show_id),
    genre_id INT REFERENCES genres(genre_id),
    PRIMARY KEY (show_id, genre_id)
);

-- Insert genre mappings
INSERT INTO netflix_content_genres (show_id, genre_id)
SELECT
    t.show_id,
    g.genre_id
FROM temp_genres_split t
JOIN genres g ON t.genre = g.genre_name;

-- Final cleanup
ALTER TABLE netflix_data DROP COLUMN listed_in;
DROP TABLE temp_genres_split;

-- Create a view that flattens genres into a comma-separated list per show
CREATE OR REPLACE VIEW netflix_with_genres AS
SELECT
    n.*,
    STRING_AGG(g.genre_name, ', ') AS genres
FROM
    netflix_data n
LEFT JOIN
    netflix_content_genres ng ON n.show_id = ng.show_id
LEFT JOIN
    genres g ON ng.genre_id = g.genre_id
GROUP BY
    n.show_id;


SELECT * FROM netflix_with_genres LIMIT 10;

SELECT COUNT(*) FROM netflix_content_genres;

SELECT COUNT(*) FROM genres;

--Q1: What are the top 5 most common genres on Netflix?
SELECT genre_name, COUNT(*) AS total_titles
FROM netflix_content_genres ng
JOIN genres g ON ng.genre_id = g.genre_id
GROUP BY genre_name
ORDER BY total_titles DESC
LIMIT 5;

--Q2: How many movies vs TV shows are there per country (Top 5 countries)?
SELECT country, type, COUNT(*) AS total
FROM netflix_data
GROUP BY country, type
ORDER BY total DESC
LIMIT 10;

--Q3: Which directors have the most titles, and what are their average durations (only movies)?
SELECT director, COUNT(*) AS total_titles, ROUND(AVG(duration_value), 1) AS avg_duration_min
FROM netflix_data
WHERE type = 'Movie' AND director != 'Unknown'
GROUP BY director
ORDER BY total_titles DESC
LIMIT 5;

--Q4: Which month adds the most new content on average over the years?
SELECT
  EXTRACT(MONTH FROM date_added) AS month,
  COUNT(*) AS total_added
FROM netflix_data
GROUP BY month
ORDER BY total_added DESC;

--Q5: Show titles that belong to both “Drama” and “Thriller” genres
SELECT nwg.title, nwg.genres
FROM netflix_with_genres nwg
WHERE genres ILIKE '%Drama%' AND genres ILIKE '%Thriller%';

--Q6: Find countries where average movie duration is > 100 minutes
SELECT country, ROUND(AVG(duration_value), 1) AS avg_duration
FROM netflix_data
WHERE duration_unit = 'min' AND type = 'Movie'
GROUP BY country
HAVING AVG(duration_value) > 100
ORDER BY avg_duration DESC;

--Q7: List TV Shows with the highest number of genres associated
SELECT
  n.title,
  COUNT(ng.genre_id) AS genre_count
FROM netflix_data n
JOIN netflix_content_genres ng ON n.show_id = ng.show_id
WHERE n.type = 'TV Show'
GROUP BY n.title
ORDER BY genre_count DESC
LIMIT 10;

