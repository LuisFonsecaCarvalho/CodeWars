-- Ah, the 2000s, what a time! It was the golden era of DVDs, with Blockbuster ruling the rental scene and Netflix beginning to make its mark. With the rise of high-speed internet and affordable DVD players, movie nights at home became a favourite pastime for many. It was a simpler time, with the biggest concerns being which new release to watch and how to avoid spoilers. It was a time of both nostalgia for the past and excitement for the future.

-- Imagine that today is 1st August of 2005, you are working in the DVD rental shop and a lottery with valuable gifts was organized for the most dedicated customers. You, as a data analyst, were asked to retrieve a list of customers who have returned all the films, along with the number of movies they have rented and the titles and rental dates of the movies.
-- Conditions:

--     For simplicity, a record that was not returned means that rental duration has expired by the day of 2005-08-01 and the customer has not returned at all the rented movie (return_date is null). If expiration is on 2005-08-01 or later (the expiration date is inclusive) and the customer has returned all the films where rental_duration has expired, then the customer participates, otherwise - is being excluded from the lottery. Please note that non-returnal could have happened more than 4 months ago.
--     rental_duration column in film table is days
--     Only rentals that occurred between the period of 2005-04-01 and 2005-07-31 inclusive should be counted for num_rentals and films_rented columns.
--     Only include customers who have rented 10 or more movies during that period.
--     Sort the results by the number of rentals in descending order.
--     If two or more customers have the same number of rentals, sort them by their last name in ascending order.
--     For each customer, list the titles and rental dates of the movies they have rented, sorted by the latest date of rented films (ignoring time component) You need to consider that if two or more movies were rented on the same day, they have to be sorted alphabetically by title. Elements should be separated by ||.
--     for the sample tests, static dump of DVD Rental Sample Database is used, for the final solution - random tests.

-- Schema
-- customer table:

-- Column       | Type     | Modifiers
-- ------------ +----------+----------
-- customer_id  | integer  | not null
-- first_name   | varchar  | not null
-- last_name    | varchar  | not null
-- email        | varchar  | not null

-- store table:

-- Column           | Type          | Modifiers
-- -----------------+---------------+----------
-- store_id         | smallint      | not null

-- inventory table:

-- Column       | Type      | Modifiers
-- ------------ +-----------+----------
-- inventory_id | integer   | not null
-- film_id      | smallint  | not null
-- store_id     | smallint  | not null

-- film table:

-- Column           | Type     | Modifiers
-- -----------------+----------+----------
-- film_id          | integer  | not null
-- title            | varchar  | not null
-- description      | text     | not null
-- rental_duration  | integer  | not null

-- rental table:

-- Column       | Type      | Modifiers
-- -------------+-----------+----------
-- rental_id    | integer   | not null
-- customer_id  | integer   | not null
-- inventory_id | integer   | not null
-- rental_date  | timestamp | not null
-- return_date  | timestamp | 

-- Desired Output

-- The desired output should look like this:

-- customer_id  | customer_name | num_rentals | films_rented
-- -------------+---------------+-------------+-------------------------
--    32        | Jami Hayes    | 22          | Samurai: 2023-02-18 || Pe..
--    14        | Hosea Jacobi  | 19          | Modern: 2023-02-18 || Ame...
-- ...


with valid_costumers as(
  SELECT
    r.customer_id
  FROM 
    rental r
  JOIN 
    inventory i 
      ON i.inventory_id = r.inventory_id 
  JOIN 
    film f 
      ON f.film_id = i.film_id
  GROUP BY 
    r.customer_id 
  HAVING 
    COUNT(*) FILTER (
      WHERE
        r.return_date IS NULL 
        AND r.rental_date + (f.rental_duration * INTERVAL '1 day')  < '2005-08-01'
    ) = 0
),
list_movies as (
   SELECT
    r.customer_id,
    COUNT(*) as num_rentals,
    STRING_AGG(
      CONCAT(f.title, ': ', TO_CHAR(r.rental_date, 'YYYY-MM-DD')),
      ' || '
      ORDER BY r.rental_date::DATE DESC, f.title ASC
    ) AS rental_info
  FROM 
    valid_costumers vc
  LEFT JOIN
    rental r
      ON vc.customer_id = r.customer_id
  JOIN 
    inventory i 
      ON i.inventory_id = r.inventory_id 
  JOIN 
    film f 
      ON f.film_id = i.film_id
  WHERE 
    r.rental_date >= '2005-04-01' AND r.rental_date < '2005-08-01'
  GROUP BY 
    r.customer_id 
  HAVING 
    COUNT(*) >= 10 
)

SELECT 
  lm.customer_id,
  CONCAT(c.first_name, ' ', c.last_name) as customer_name,
  lm.num_rentals,
  lm.rental_info as films_rented
FROM  
  list_movies lm
JOIN
  customer c
  ON c.customer_id = lm.customer_id
  ORDER BY num_rentals DESC, c.last_name ASC