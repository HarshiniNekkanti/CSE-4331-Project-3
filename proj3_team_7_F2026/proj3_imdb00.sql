-- CSE 4331 Project 3 - Writing SQL Queries and understanding Indexes
-- Team 7

SET ECHO ON
SET FEEDBACK ON
SET TIMING ON
SET LINESIZE 150
SET PAGESIZE 100

SPOOL proj3_imdb00_output.txt

-- Q1. Retrieve by the years (for any 10 year period), the count of movies
--     produced in a genre() whose rating is greater than the average rating 
--     of movies in that genre for that year.

WITH horror_genre AS(
    SELECT tb.startyear, tr.averagerating
    FROM IMDB00.TITLE_BASICS tb, IMDB00.TITLE_RATINGS tr
    WHERE tb.tconst = tr.tconst
    AND tb.titletype = 'movie'
    AND tb.genres LIKE 'Horror'
    AND tb.startyear LIKE '200%'
),
yearly_average_rating AS(
    SELECT startyear, AVG(averagerating) AS avg_rating
    FROM horror_genre
    GROUP BY startyear
)
SELECT hg.startyear, 'Horror' AS genres, COUNT(*) AS above_avg
FROM horror_genre hg, yearly_average_rating yr
WHERE hg.startyear = yr.startyear
    AND hg.averagerating > yr.avg_rating
GROUP BY hg.startyear
ORDER BY hg.startyear;

-- Q2. Retrieve the average ratings of the movies by genre for a 
--     5-year period.

SELECT tb.startyear, tb.genres, AVG(tr.averagerating) AS avg_rating
FROM IMDB00.TITLE_BASICS tb, IMDB00.TITLE_RATINGS tr
WHERE tb.tconst = tr.tconst
    AND tb.titletype = 'movie'
    AND tb.startyear BETWEEN '2015' AND '2019'
    AND tb.genres IN ('Drama', 'Horror', 'Thriller', 'Sci-Fi')
GROUP BY tb.startyear, tb.genres
ORDER BY tb.startyear, tb.genres;

-- Q3. Find the number of movies done by favorite actor and actress
--     for each year.

-- First for favorite actor
SELECT nb.primaryname || ',' || tb.startyear || ',' || COUNT(*)
FROM IMDB00.NAME_BASICS nb, IMDB00.TITLE_PRINCIPALS tp, IMDB00.TITLE_BASICS tb
WHERE nb.nconst = tp.nconst
    AND tp.tconst = tb.tconst
    AND tb.startyear NOT LIKE '\N'
    AND tb.titletype = 'movie'
    AND nb.primaryname = 'Tom Holland'
    AND tp.category = 'actor'
GROUP BY nb.primaryname, tb.startyear
ORDER BY COUNT(*) DESC, tb.startyear;

-- Next for favorite actress
SELECT nb.primaryname || ',' || tb.startyear || ',' || COUNT(*)
FROM IMDB00.NAME_BASICS nb, IMDB00.TITLE_PRINCIPALS tp, IMDB00.TITLE_BASICS tb
WHERE nb.nconst = tp.nconst
    AND tp.tconst = tb.tconst
    AND tb.startyear NOT LIKE '\N'
    AND tb.titletype = 'movie'
    AND nb.primaryname = 'Jennifer Lawrence'
    AND tp.category = 'actress'
GROUP BY nb.primaryname, tb.startyear
ORDER BY COUNT(*) DESC, tb.startyear;

SPOOL OFF
