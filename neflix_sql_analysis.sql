create database Netflix;
use Netflix;
CREATE TABLE netflix_titles (
    show_id VARCHAR(20),
    type VARCHAR(20),
    title VARCHAR(255),
    director VARCHAR(255),
    cast VARCHAR(1000),
    country VARCHAR(255),
    date_added DATE,
    release_year YEAR,
    rating VARCHAR(20),
    duration VARCHAR(50),
    listed_in VARCHAR(500),
    description TEXT
);
select * from netflix_titles;
-- How many total records are present in the Netflix dataset?
select count(show_id) as total_records from netflix_titles;
-- How many Movies and TV Shows are available?
select type, count(type) as total_count from netflix_titles group by type;
-- Display the title, type, release_year, and rating of all titles.
select title, type, release_year, rating from netflix_titles;
 -- Find all movies released in 2020.
 select title, release_year, type from netflix_titles where release_year = 2020 and type = 'movie';
 -- Find all TV Shows with a TV-MA rating.
 select * from netflix_titles where type = 'TV Show' and rating = 'TV-MA';
 -- List the titles released after 2015, ordered by release_year from newest to oldest.
 select title, release_year from netflix_titles where release_year > 2015 order by release_year desc;
--  Find the minimum and maximum release year in the dataset.
 select min(release_year) as earliest_movie_year, max(release_year) as latest_movie_year from netflix_titles;
 --  How many titles have a missing (NULL) director?
 select count(title), director from netflix_titles where director = '';
 -- Display all unique values available in the rating column.
 select distinct rating from netflix_titles where rating is not null order by rating;
 -- Find the top 10 most recently released titles based on release_year.
 select title, release_year from netflix_titles order by release_year desc limit 10;
 -- How many Movies and TV Shows were added to Netflix for each year?
 select release_year, type, count(type) as total_titles from netflix_titles group by release_year,type order by release_year;
 -- Find the top 10 countries with the highest number of Netflix titles.
 select country, count(title) as title_count from netflix_titles where country != '' group by country order by title_count desc limit 10;
 --  What is the average release year of Movies vs TV Shows?
select type, round(avg(release_year)) as avg_release_year from netflix_titles group by type;
-- Find the number of titles released in each year and display the results in descending order of title count.
select release_year, count(title) as title_count from netflix_titles group by release_year order by title_count desc;
-- Find all directors who have directed more than 5 titles. 
select director, count(title) as title_count from netflix_titles where director != '' group by director having title_count > 5 order by title_count desc;
-- Which rating has the highest number of titles?
select rating, count(title) as title_count from netflix_titles group by rating order by title_count desc limit 1; 
-- Find the number of Movies released each year between 2010 and 2021.
select release_year, count(type) as movie_count from netflix_titles where type = 'movie' and release_year between 2010 and 2021 group by release_year order by release_year;
-- Find the top 10 directors with the highest number of titles, excluding NULL directors.
select director, count(title) as title_count from netflix_titles where director != '' group by director order by title_count desc limit 10;
-- Find countries that have produced more than 100 Netflix titles.
select country, count(title) as title_count from netflix_titles  where country != '' group by country having title_count > 10 order by title_count desc;
-- Find the average number of seasons for TV Shows, considering only records where the duration contains "Seasons".
select (select round(avg(duration),2) from netflix_titles where type = 'TV Show') as avg_season from netflix_titles where type = 'TV Show' group by duration;
select (select round(avg(cast(replace(duration, ' Seasons', '') as unsigned)),2) from netflix_titles where type = 'TV Show') as avg_seoasons;
-- Find the top 5 countries for Movies and the top 5 countries for TV Shows separately. 
select type, country, title_count, country_rank from (select type, country, title_count, row_number() over (partition by type order by title_count desc) as country_rank from(select type, country, count(title) as title_count from netflix_titles where country != '' group by type,country) as country_list) as ranked_countries where country_rank <=5;
select type, country, title_count, row_number() over (partition by type order by title_count desc) as country_rank from(select type, country, count(title) as title_count from netflix_titles where country != '' group by type,country) as country_list;
-- For each year, calculate the percentage of Netflix titles that were Movies vs TV Shows.
select release_year, type, round(count(title) *100 /(select count(t2.title) from netflix_titles t2 where t2.release_year = netflix_titles.release_year),2) as percentage_of_titles from netflix_titles group by release_year, type order by release_year;
-- Find the year-over-year change in the number of titles added to Netflix.
select release_year, title_count, lag(title_count) over (order by release_year) as previous_year_count, (title_count - lag(title_count) over (order by release_year)) as yoy_change from (select release_year, count(title) as title_count from netflix_titles group by release_year) as title_Added order by release_year; 
-- Rank directors based on the number of titles they have directed using a window function. 
select director, title_count, dense_rank() over (order by title_count desc) as director_rank from (select director, count(title) as title_count from netflix_titles where director <> '' group by director) as total_title order by title_count desc;
--  Find the top 3 most common ratings within each type (Movie and TV Show) using ROW_NUMBER() or DENSE_RANK().
select type, rating, rating_count, rating_rank from (select type, rating, rating_count, dense_rank() over (partition by type order by rating_count desc) as rating_rank from (select type, rating, count(rating) as rating_count from netflix_titles group by type,rating order by rating_count desc ) as counted_rating) as ranked_rating where rating_rank <=3;
-- Find the countries whose number of Netflix titles is above the overall average number of titles per country.
select country, count(title) as title_count from netflix_titles  where country <> '' group by country having title_count > (select avg(title_count) as avg_title_count from (select country, count(title) as title_count from netflix_titles where country <> '' group by country) as country_count) order by title_count desc;
-- Find the most productive directors for each year, based on the number of titles released in that year.
select release_year, director, title_count, director_rank from (select release_year, director, title_count, dense_rank() over (partition by release_year order by title_count desc) as director_rank from (select release_year, director, count(title) as title_count from netflix_titles where director <> '' group by director,release_year) as title_release) as ranked_director where director_rank =1 order by title_count desc, release_year desc; 
-- Calculate the running total of Netflix titles by release year using a window function.
select release_year, title_count, sum(title_count) over (order by release_year) as running_total_count from (select release_year, count(title) as title_count from netflix_titles group by release_year) as counted_title; 
-- Find the percentage contribution of each genre in the dataset using the listed_in column.

