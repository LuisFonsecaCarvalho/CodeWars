-- Given the the schema presented below find two actors who cast together the most and list titles of only those movies they were casting together. Order the result set alphabetically by the movie title.
-- Table film_actor

--  Column     | Type                        | Modifiers
-- ------------+-----------------------------+----------
-- actor_id    | smallint                    | not null
-- film_id     | smallint                    | not null
-- ...

-- Table actor

--  Column     | Type                        | Modifiers
-- ------------+-----------------------------+----------
-- actor_id    | integer                     | not null 
-- first_name  | character varying(45)       | not null
-- last_name   | character varying(45)       | not null
-- ...

-- Table film

--  Column     | Type                        | Modifiers
-- ------------+-----------------------------+----------
-- film_id     | integer                     | not null
-- title       | character varying(255)      | not null
-- ...

-- The desired output:

-- first_actor | second_actor | title
-- ------------+--------------+--------------------
-- John Doe    | Jane Doe     | The Best Movie Ever
-- ...

--     first_actor - Full name (First name + Last name separated by a space)
--     second_actor - Full name (First name + Last name separated by a space)
--     title - Movie title

-- Note: actor_id of the first_actor should be lower then actor_id of the second_actor

-- Replace with your SQL Query
with colabs as(
  SELECT 
    fa.actor_id as first_actor,
    st.actor_id as second_actor,
    st.film_id as movie_shared
  FROM
    film_actor fa 
  LEFT JOIN 
    film_actor st ON 
      st.film_id = fa.film_id and 
      st.actor_id > fa.actor_id
),
count_shared_movies as(
  SELECT 
    first_actor,
    count(movie_shared) as total_shared_movies,
    second_actor,
    ROW_NUMBER() OVER(ORDER BY count(movie_shared) DESC) as rn
  FROM 
    colabs
  GROUP BY first_actor, second_actor
)
SELECT 
  CONCAT(a1.first_name, ' ', a1.last_name) AS first_actor, 
  CONCAT(a2.first_name, ' ', a2.last_name) AS second_actor, 
  f.title as title
FROM
  count_shared_movies sm
JOIN
  actor a1 ON  sm.first_actor = a1.actor_id
JOIN
  actor a2 ON sm.second_actor = a2.actor_id
JOIN 
  film_actor fa1 ON fa1.actor_id = sm.first_actor  
JOIN
  film_actor fa2 ON fa2.actor_id = sm.second_actor AND fa1.film_id = fa2.film_id
JOIN
  film f ON fa1.film_id = f.film_id
WHERE  sm.rn = 1
ORDER BY title ASC;
