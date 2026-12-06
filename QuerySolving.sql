USE sql_projectp2;

SELECT DISTINCT show_type from netflix;
-- Queries for business problems --
SELECT DISTINCT show_type FROM netflix; 

-- 1. Count the number of movies vs tv shows -- 
SELECT show_type, COUNT(*) AS typesOfShow FROM netflix
GROUP BY show_type;

-- 2. Find the most common rating for movies and TV shows --

SELECT show_type, rating
FROM
(
	SELECT show_type, rating, COUNT(*) AS ratingCount,
	RANK() OVER(PARTITION BY show_type ORDER BY COUNT(*) DESC) AS ranking FROM netflix 
	group by show_type, rating
) as t1
WHERE
ranking=1 ;
-- ORDER BY show_type, count(*) DESC;

-- 3 Select all the movies released in a particlar year --
SELECT 
    show_id, 
    title, 
    released_year 
FROM netflix
WHERE show_type = 'Movie' 
  AND released_year = 2020;
  
  -- 4. Find the top 5 countries with most content on Netflix --
SELECT 
    country,
    COUNT(show_id) AS contentProduced
FROM netflix
WHERE country IS NOT NULL
GROUP BY country
ORDER BY contentProduced DESC
LIMIT 5;

-- 5. Identify the longest movie --

SELECT 
    title,
    duration,
    CAST(SUBSTRING_INDEX(duration, ' ', 1) AS UNSIGNED) AS minutes
FROM netflix
WHERE show_type = 'Movie'
AND duration IS NOT NULL
ORDER BY minutes DESC
LIMIT 1;

-- 6. Find content added in last 5 years --

SELECT 
    MAX(STR_TO_DATE(date_added, '%M %d, %Y')) AS latest_date,
    MIN(STR_TO_DATE(date_added, '%M %d, %Y')) AS earliest_date
FROM netflix;

SELECT *
FROM netflix
WHERE STR_TO_DATE(date_added, '%M %d, %Y')
      >= CURRENT_DATE() - INTERVAL 10 YEAR;
      -- WE write 10 since theres nothing in the dataset which got released in last 5 years from 3rd dec 2026-- 

-- Find content added to Netflix during the last 5 years of available dataset records--

SELECT 
    title,
    released_year,
    date_added
FROM netflix
WHERE released_year BETWEEN 
    (
        SELECT YEAR(MAX(STR_TO_DATE(date_added, '%M %d, %Y'))) - 5
        FROM netflix
    )
    AND
    (
        SELECT YEAR(MAX(STR_TO_DATE(date_added, '%M %d, %Y')))
        FROM netflix
    );
    
    
    -- 7. Find all the movies/tv shows directed by Rajiv chilaka -- 
    SELECT * FROM netflix
    WHERE director LIKE '%Rajiv Chilaka%';
    
    -- 8. List all tv shows with more than 5 seasons -- 
    SELECT * from netflix
    WHERE show_type = 'TV Show' AND
    DURATION>'5 seasons'
    ;
    
-- 9. Count the number of content items in each genre --
SELECT 
    genre,
    COUNT(*) AS total_content
FROM netflix,
JSON_TABLE(
    CONCAT('["', REPLACE(listed_in, ', ', '","'), '"]'),
    '$[*]' COLUMNS (genre VARCHAR(100) PATH '$')
) AS t
GROUP BY genre
ORDER BY total_content DESC;

-- 10. Find each year and average number of content release IN india on netflix 
-- and return top 5 year with highest avg content release --
WITH yearly_content AS
(    
	SELECT  
		YEAR(str_to_date(date_added, '%M %d, %Y')) AS yearAdded, 
        COUNT(*) AS total_content
	FROM netflix WHERE country = 'INDIA'
	GROUP BY yearAdded
    )
    SELECT yearAdded, total_content, ROUND(AVG(total_content) OVER(),2) AS avg_content,
		ROUND(
			total_content * 100.0 / SUM(total_content) OVER(),2
        ) AS percentageContributed
        FROM yearly_content ORDER BY total_content;

-- 11. List all movies that are documentaries --
SELECT * FROM netflix
WHERE listed_in LIKE '%documentaries';

-- 12. Find all content without --
SELECT * FROM netflix WHERE director IS NULL;

--  13. FIND HOW MANY MOVIES actor 'Salman Khan' Appeared in last 10 years--
-- SELECT released_year,title FROM netflix
SELECT COUNT(*) FROM netflix
WHERE casts LIKE '%Salman Khan%' AND
released_year > 
(
SELECT YEAR(MAX(STR_TO_DATE(date_added, '%M %d, %Y')))-10 FROM netflix
) 
AND released_year<=(
SELECT YEAR(MAX(STR_TO_DATE(date_added, '%M %d, %Y'))) FROM netflix
) 
 AND show_type='Movie' ;
 
 -- 14. Find the top 10 actors who have appeared in the highest number of movies produced in india --
SELECT
    casting,
    COUNT(DISTINCT show_id) AS tot_appearance
FROM netflix,
JSON_TABLE(
    CONCAT('["', REPLACE(casts, ', ', '","'), '"]'),
    '$[*]' COLUMNS (
        casting VARCHAR(100) PATH '$'
    )
) AS t
WHERE country LIKE '%India%'
AND show_type = 'Movie'
AND casts IS NOT NULL
GROUP BY casting
ORDER BY tot_appearance DESC
LIMIT 10;

-- 15. Categorize the content based on the presence of the keywords 'kill' and 'violence'
-- in the description field. Label content containing these keywords as 'Bad' and all other
-- content as 'Good'. Count how many items fall into each category
SELECT
    CASE
        WHEN show_description LIKE '%kill%'
          OR show_description LIKE '%violence%'
        THEN 'Bad'
        ELSE 'Good'
    END AS category,
    COUNT(*) AS total_content
FROM netflix
GROUP BY category;
 
