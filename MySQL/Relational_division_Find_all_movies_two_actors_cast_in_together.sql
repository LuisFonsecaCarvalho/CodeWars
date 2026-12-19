-- Given film_actor and film tables from the DVD Rental sample database find all movies both Sidney Crowe (actor_id = 105) and Salma Nolte (actor_id = 122) cast in together and order the result set alphabetically.
-- film schema

--  Column     | Type                        | Modifiers
-- ------------+-----------------------------+----------
-- title       | character varying(255)      | not null
-- film_id     | smallint                    | not null

-- film_actor schema

--  Column     | Type                        | Modifiers
-- ------------+-----------------------------+----------
-- actor_id    | smallint                    | not null
-- film_id     | smallint                    | not null
-- last_update | timestamp without time zone | not null 

-- actor schema

--  Column     | Type                        | Modifiers
-- ------------+-----------------------------+----------
-- actor_id    | integer                     | not null 
-- first_name  | character varying(45)       | not null
-- last_name   | character varying(45)       | not null
-- last_update | timestamp without time zone | not null 

-- The desired output:

-- title
-- -------------
-- Film Title 1
-- Film Title 2

WITH sidney_moveis as (
  SELECT film_id from film_actor where actor_id = 105
)

SELECT 
title 
from film 
where film_id in (SELECT film_id from film_actor where actor_id = 122 and film_id in (select * from sidney_moveis))
order by title asc


-- or

SELECT 
  f.title 
from film f
join film_actor a
  on f.film_id = a.film_id
where a.actor_id in (105, 122)
group by f.film_id HAVING COUNT(*)=2
order by f.title asc