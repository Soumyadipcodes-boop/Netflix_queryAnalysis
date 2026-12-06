# Netflix_queryAnalysis of Movies and TV shows Data analysis using SQL

![Netflix logo](https://github.com/Soumyadipcodes-boop/Netflix_queryAnalysis/blob/main/netflix-logo-netflix-icon-free-free-vector.jpg)

## Overview
This project involves a comprehensive analysis of Netflix's movies and TV shows data using SQL. The goal is to extract valuable insights and answer various business questions based on the dataset. The following README provides a detailed account of the project's objectives, business problems, solutions, findings, and conclusions.

## Objectives

- Analyze the distribution of content types (movies vs TV shows).
- Identify the most common ratings for movies and TV shows.
- List and analyze content based on release years, countries, and durations.
- Explore and categorize content based on specific criteria and keywords.

## Dataset

The data for this project is sourced from the Kaggle dataset:

- **Dataset Link:** [Movies Dataset](https://www.kaggle.com/datasets/shivamb/netflix-shows?resource=download)

## Schema

```sql
DROP TABLE IF EXISTS netflix;
CREATE TABLE netflix
(
    show_id      VARCHAR(5),
    type         VARCHAR(10),
    title        VARCHAR(250),
    director     VARCHAR(550),
    casts        VARCHAR(1050),
    country      VARCHAR(550),
    date_added   VARCHAR(55),
    release_year INT,
    rating       VARCHAR(15),
    duration     VARCHAR(15),
    listed_in    VARCHAR(250),
    description  VARCHAR(550)
);
```

## Business Problems and Solutions

### 1. Count the Number of Movies vs TV Shows

```sql
SELECT show_type, COUNT(*) AS typesOfShow FROM netflix
GROUP BY show_type;
```

**Objective:** Determine the distribution of content types on Netflix.

### 2. Find the Most Common Rating for Movies and TV Shows

```sql
SELECT show_type, rating
FROM
(
	SELECT show_type, rating, COUNT(*) AS ratingCount,
	RANK() OVER(PARTITION BY show_type ORDER BY COUNT(*) DESC) AS ranking FROM netflix 
	group by show_type, rating
) as t1
WHERE
ranking=1 ;
```

**Objective:** Identify the most frequently occurring rating for each type of content.

### 3. List All Movies Released in a Specific Year (e.g., 2020)

```sql
SELECT 
    show_id, 
    title, 
    released_year 
FROM netflix
WHERE show_type = 'Movie' 
  AND released_year = 2020;
```

**Objective:** Retrieve all movies released in a specific year.

### 4. Find the Top 5 Countries with the Most Content on Netflix

```sql
SELECT 
    country,
    COUNT(show_id) AS contentProduced
FROM netflix
WHERE country IS NOT NULL
GROUP BY country
ORDER BY contentProduced DESC
LIMIT 5;
```

**Objective:** Identify the top 5 countries with the highest number of content items.

### 5. Identify the Longest Movie

```sql
SELECT 
    title,
    duration,
    CAST(SUBSTRING_INDEX(duration, ' ', 1) AS UNSIGNED) AS minutes
FROM netflix
WHERE show_type = 'Movie'
AND duration IS NOT NULL
ORDER BY minutes DESC
LIMIT 1;
```

**Objective:** Find the movie with the longest duration.

### 6. Find Content Added in the Last 5 Years

```sql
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
    
```

**Objective:** Retrieve content added to Netflix in the last 5 years.

### 7. Find All Movies/TV Shows by Director 'Rajiv Chilaka'

```sql
  -- 7. Find all the movies/tv shows directed by Rajiv chilaka -- 
    SELECT * FROM netflix
    WHERE director LIKE '%Rajiv Chilaka%';
```

**Objective:** List all content directed by 'Rajiv Chilaka'.

### 8. List All TV Shows with More Than 5 Seasons

```sql
SELECT * from netflix
    WHERE show_type = 'TV Show' AND
    DURATION>'5 seasons'
    ;
```

**Objective:** Identify TV shows with more than 5 seasons.

### 9. Count the Number of Content Items in Each Genre

```sql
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
```

**Objective:** Count the number of content items in each genre.

### 10.Find each year and the average numbers of content release in India on netflix. 
return top 5 year with highest avg content release!

```sql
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
```

**Objective:** Calculate and rank years by the average number of content releases by India.

### 11. List All Movies that are Documentaries

```sql
SELECT * 
FROM netflix
WHERE listed_in LIKE '%Documentaries';
```

**Objective:** Retrieve all movies classified as documentaries.

### 12. Find All Content Without a Director

```sql
SELECT * 
FROM netflix
WHERE director IS NULL;
```

**Objective:** List content that does not have a director.

### 13. Find How Many Movies Actor 'Salman Khan' Appeared in the Last 10 Years

```sql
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
```

**Objective:** Count the number of movies featuring 'Salman Khan' in the last 10 years.

### 14. Find the Top 10 Actors Who Have Appeared in the Highest Number of Movies Produced in India

```sql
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

```

**Objective:** Identify the top 10 actors with the most appearances in Indian-produced movies.

### 15. Categorize Content Based on the Presence of 'Kill' and 'Violence' Keywords

```sql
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
```

**Objective:** Categorize content as 'Bad' if it contains 'kill' or 'violence' and 'Good' otherwise. Count the number of items in each category.

## Findings and Conclusion

- **Content Distribution:** The dataset contains a diverse range of movies and TV shows with varying ratings and genres.
- **Common Ratings:** Insights into the most common ratings provide an understanding of the content's target audience.
- **Geographical Insights:** The top countries and the average content releases by India highlight regional content distribution.
- **Content Categorization:** Categorizing content based on specific keywords helps in understanding the nature of content available on Netflix.

This analysis provides a comprehensive view of Netflix's content and can help inform content strategy and decision-making.



## Author - Soumyadip Mukherjee

This project is part of my portfolio, showcasing the SQL skills essential for data analyst roles. If you have any questions, feedback, or would like to collaborate, feel free to get in touch!


Thank you for your support, and I look forward to connecting with you!
