-- CSE 4331 Project 3 - Writing SQL Queries and understanding Indexes
-- Team 7

SET ECHO ON
SET FEEDBACK ON
SET TIMING ON
SET LINESIZE 150
SET PAGESIZE 100

SPOOL proj3_imdb01_output.txt

-- Q1. Retrieve by the years (for any 10 year period), the count of movies
--     produced in a genre() whose rating is greater than the average rating 
--     of movies in that genre for that year.

-- INDEX CONFIGURATION 1
-- TB_STARTYEAR_GENRES_IDX and TR_TCONST_IDX

WITH horror_genre AS
(
    SELECT 
        /*+
            INDEX(tb TB_STARTYEAR_GENRES_IDX)
            INDEX(tr TR_TCONST_IDX)
        */
        tb.startyear, tr.averagerating 
    FROM IMDB01.TITLE_BASICS tb, IMDB01.TITLE_RATINGS tr
    WHERE tb.tconst = tr.tconst 
    AND tb.titletype = 'movie'
    AND tb.genres = 'Horror'
    AND tb.startyear LIKE '200%'
),
yearly_average_rating AS
(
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

-- INDEX CONFIGURATION 2
-- TB_GENRES_BITMAP_IDX and TR_TCONST_IDX

WITH horror_genre AS
(
    SELECT
        /*+
            INDEX(tb TB_GENRES_BITMAP_IDX)
            INDEX(tr TR_TCONST_IDX)
            NO_INDEX(tb TB_STARTYEAR_GENRES_IDX
                       TB_TTYPE_GENRES_IDX
                       TB_TITLETYPE_BITMAP_IDX
                       SYS_C00948176)
        */
        tb.startyear, tr.averagerating
    FROM IMDB01.TITLE_BASICS tb, IMDB01.TITLE_RATINGS tr
    WHERE tb.tconst = tr.tconst
    AND tb.titletype = 'movie'
    AND tb.genres = 'Horror'
    AND tb.startyear LIKE '200%'
),
yearly_average_rating AS
(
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

-- INDEX CONFIGURATION 3
-- TB_TTYPE_GENRES_IDX and TR_TCONST_IDX

WITH horror_genre AS
(
    SELECT
        /*+
            INDEX(tb TB_TTYPE_GENRES_IDX)
            INDEX(tr TR_TCONST_IDX)
            NO_INDEX(tb TB_STARTYEAR_GENRES_IDX
                       TB_GENRES_BITMAP_IDX
                       TB_TITLETYPE_BITMAP_IDX
                       SYS_C00948176)
        */
        tb.startyear, tr.averagerating
    FROM IMDB01.TITLE_BASICS tb, IMDB01.TITLE_RATINGS tr
    WHERE tb.tconst = tr.tconst
    AND tb.titletype = 'movie'
    AND tb.genres = 'Horror'
    AND tb.startyear LIKE '200%'
),
yearly_average_rating AS
(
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

-- INDEX CONFIGURATION 1
-- TB_STARTYEAR_GENRES_IDX and TR_TCONST_IDX

SELECT 
    /*+
        INDEX(tb TB_STARTYEAR_GENRES_IDX)
        INDEX(tr TR_TCONST_IDX)
    */
    tb.startyear, tb.genres, AVG(tr.averagerating) AS yearly_avg
FROM IMDB01.TITLE_BASICS tb, IMDB01.TITLE_RATINGS tr
WHERE tb.tconst = tr.tconst
  AND tb.titletype = 'movie'
  AND tb.startyear BETWEEN '2015' AND '2019'
  AND tb.genres IN ('Drama', 'Horror', 'Thriller', 'Sci-Fi')
GROUP BY tb.startyear, tb.genres
ORDER BY tb.startyear, tb.genres;

-- INDEX CONFIGURATION 2
-- TB_GENRES_BITMAP_IDX and TR_TCONST_IDX

SELECT
    /*+
        INDEX(tb TB_GENRES_BITMAP_IDX)
        INDEX(tr TR_TCONST_IDX)
        NO_INDEX(tb TB_STARTYEAR_GENRES_IDX
                    TB_TTYPE_GENRES_IDX
                    TB_TITLETYPE_BITMAP_IDX
                    SYS_C00948176)
    */
    tb.startyear, tb.genres,
    AVG(tr.averagerating) AS yearly_avg
FROM IMDB01.TITLE_BASICS tb, IMDB01.TITLE_RATINGS tr
WHERE tb.tconst = tr.tconst
  AND tb.titletype = 'movie'
  AND tb.startyear BETWEEN '2015' AND '2019'
  AND tb.genres IN ('Drama', 'Horror', 'Thriller', 'Sci-Fi')
GROUP BY tb.startyear, tb.genres
ORDER BY tb.startyear, tb.genres;

-- INDEX CONFIGURATION 3
-- TB_TTYPE_GENRES_IDX and TR_TCONST_IDX

SELECT
    /*+
        INDEX(tb TB_TTYPE_GENRES_IDX)
        INDEX(tr TR_TCONST_IDX)
        NO_INDEX(tb TB_STARTYEAR_GENRES_IDX
                    TB_GENRES_BITMAP_IDX
                    TB_TITLETYPE_BITMAP_IDX
                    SYS_C00948176)
    */
    tb.startyear, tb.genres,
    AVG(tr.averagerating) AS yearly_avg
FROM IMDB01.TITLE_BASICS tb, IMDB01.TITLE_RATINGS tr
WHERE tb.tconst = tr.tconst
  AND tb.titletype = 'movie'
  AND tb.startyear BETWEEN '2015' AND '2019'
  AND tb.genres IN ('Drama', 'Horror', 'Thriller', 'Sci-Fi')
GROUP BY tb.startyear, tb.genres
ORDER BY tb.startyear, tb.genres;

-- Q3. Find the number of movies done by favorite actor and actress
--     for each year.

-- INDEX CONFIGURATION 1
-- NB_PRIMARYNAME_IDX
-- TP_NCONST_CAT_TCONST_IDX
-- SYS_C00948176

SELECT
    /*+ INDEX(nb NB_PRIMARYNAME_IDX)
        INDEX(tp TP_NCONST_CAT_TCONST_IDX)
        INDEX(tb SYS_C00948176)
        NO_INDEX(nb SYS_C00948177) */
    nb.primaryname || ',' || tb.startyear || ',' || COUNT(*) AS movie_count
FROM IMDB01.NAME_BASICS nb, IMDB01.TITLE_PRINCIPALS tp, IMDB01.TITLE_BASICS tb
WHERE nb.nconst = tp.nconst
  AND tp.tconst = tb.tconst
  AND tb.startyear NOT LIKE '\N'
  AND tb.titletype = 'movie'
  AND nb.primaryname = 'Tom Holland'
  AND tp.category = 'actor'
GROUP BY nb.primaryname, tb.startyear
ORDER BY COUNT(*) DESC, tb.startyear;

SELECT
    /*+ INDEX(nb NB_PRIMARYNAME_IDX)
        INDEX(tp TP_NCONST_CAT_TCONST_IDX)
        INDEX(tb SYS_C00948176)
        NO_INDEX(nb SYS_C00948177) */
    nb.primaryname || ',' || tb.startyear || ',' || COUNT(*) AS movie_count
FROM IMDB01.NAME_BASICS nb, IMDB01.TITLE_PRINCIPALS tp, IMDB01.TITLE_BASICS tb
WHERE nb.nconst = tp.nconst
  AND tp.tconst = tb.tconst
  AND tb.startyear NOT LIKE '\N'
  AND tb.titletype = 'movie'
  AND nb.primaryname = 'Jennifer Lawrence'
  AND tp.category = 'actress'
GROUP BY nb.primaryname, tb.startyear
ORDER BY COUNT(*) DESC, tb.startyear;

-- INDEX CONFIGURATION 2
-- NB_PRIMARYNAME_IDX and TP_NCONST_CAT_TCONST_IDX
-- full scan on TITLE_BASICS

SELECT
    /*+ INDEX(nb NB_PRIMARYNAME_IDX)
        INDEX(tp TP_NCONST_CAT_TCONST_IDX)
        FULL(tb)
        NO_INDEX(nb SYS_C00948177)
        NO_INDEX(tb SYS_C00948176) */
    nb.primaryname || ',' || tb.startyear || ',' || COUNT(*) AS movie_count
FROM IMDB01.NAME_BASICS nb, IMDB01.TITLE_PRINCIPALS tp, IMDB01.TITLE_BASICS tb
WHERE nb.nconst = tp.nconst
  AND tp.tconst = tb.tconst
  AND tb.startyear NOT LIKE '\N'
  AND tb.titletype = 'movie'
  AND nb.primaryname = 'Tom Holland'
  AND tp.category = 'actor'
GROUP BY nb.primaryname, tb.startyear
ORDER BY COUNT(*) DESC, tb.startyear;

SELECT
    /*+ INDEX(nb NB_PRIMARYNAME_IDX)
        INDEX(tp TP_NCONST_CAT_TCONST_IDX)
        FULL(tb)
        NO_INDEX(nb SYS_C00948177)
        NO_INDEX(tb SYS_C00948176) */
    nb.primaryname || ',' || tb.startyear || ',' || COUNT(*) AS movie_count
FROM IMDB01.NAME_BASICS nb, IMDB01.TITLE_PRINCIPALS tp, IMDB01.TITLE_BASICS tb
WHERE nb.nconst = tp.nconst
  AND tp.tconst = tb.tconst
  AND tb.startyear NOT LIKE '\N'
  AND tb.titletype = 'movie'
  AND nb.primaryname = 'Jennifer Lawrence'
  AND tp.category = 'actress'
GROUP BY nb.primaryname, tb.startyear
ORDER BY COUNT(*) DESC, tb.startyear;

-- INDEX CONFIGURATION 3
--NB_PRIMARYNAME_IDX and SYS_C00948176
-- full scan on TITLE_PRINCIPALS

SELECT
    /*+ INDEX(nb NB_PRIMARYNAME_IDX)
        FULL(tp)
        INDEX(tb SYS_C00948176)
        NO_INDEX(nb SYS_C00948177)
        NO_INDEX(tp TP_NCONST_CAT_TCONST_IDX) */
    nb.primaryname || ',' || tb.startyear || ',' || COUNT(*) AS movie_count
FROM IMDB01.NAME_BASICS nb,
     IMDB01.TITLE_PRINCIPALS tp,
     IMDB01.TITLE_BASICS tb
WHERE nb.nconst = tp.nconst
  AND tp.tconst = tb.tconst
  AND tb.startyear NOT LIKE '\N'
  AND tb.titletype = 'movie'
  AND nb.primaryname = 'Tom Holland'
  AND tp.category = 'actor'
GROUP BY nb.primaryname, tb.startyear
ORDER BY COUNT(*) DESC, tb.startyear;

SELECT
    /*+ INDEX(nb NB_PRIMARYNAME_IDX)
        FULL(tp)
        INDEX(tb SYS_C00948176)
        NO_INDEX(nb SYS_C00948177)
        NO_INDEX(tp TP_NCONST_CAT_TCONST_IDX) */
    nb.primaryname || ',' || tb.startyear || ',' || COUNT(*) AS movie_count
FROM IMDB01.NAME_BASICS nb,
     IMDB01.TITLE_PRINCIPALS tp,
     IMDB01.TITLE_BASICS tb
WHERE nb.nconst = tp.nconst
  AND tp.tconst = tb.tconst
  AND tb.startyear NOT LIKE '\N'
  AND tb.titletype = 'movie'
  AND nb.primaryname = 'Jennifer Lawrence'
  AND tp.category = 'actress'
GROUP BY nb.primaryname, tb.startyear
ORDER BY COUNT(*) DESC, tb.startyear;


SPOOL OFF
EXIT
