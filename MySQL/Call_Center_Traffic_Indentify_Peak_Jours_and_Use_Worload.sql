-- Write an SQL query to analyze call volume data for a customer support center. The analysis should focus on identifying peak, off-peak, and quiet hours on a specific date, as well as determining the maximum number of calls handled by a single user during each hour.

-- We have calls table:

--     id: (primary key, integer)
--     username: (string), representing the user who handled the call
--     called_time: (timestamp), representing when the call was made

-- Requirements:

--     Date Filter:
--         Analyze calls only for the date 2023-12-14.
--     Time Range:
--         For this analysis, consider the working hours from 9 AM to just before 7 PM. Specifically, you need to analyze call data for each hour within this range. Each hour in the output should represent the calls that occurred during that hour. The time range for each hour is defined as follows:
--             The "9 AM" column should include all calls that happened from 9:00 AM to 9:59:59 AM.
--             Similarly, each subsequent hour column (e.g., "10 AM", "11 AM", etc.) should include calls from the start of the hour (HH:00:00) to the end of that hour (HH:59:59).
--             The final hour, "6 PM", will include calls from 6:00 PM to 6:59:59 PM.
--     Call Volume Analysis:
--         Determine the total number of calls for each hour within the specified time range.
--         Identify the hours as 'Peak Hour', 'Off-Peak Hour', or 'Quiet Hour' based on call volume:
--             Peak Hour: The hour with the highest call volume.
--             Off-Peak Hour: The next three hours with the highest call volume.
--             Quiet Hour: All other hours.
--     Ranking Mechanism:
--         Rank the hours based on the volume of calls. In case of a tie, give a higher rank to the earlier hour.
--     Maximum Calls by Single User:
--         For each hour, determine the maximum number of calls handled by any single user.
--     Output Format:
--         Display the hour in a user-friendly format (e.g., '9 AM', '10 AM', ...).
--         Include columns for the hour, total call count, maximum calls by a single user, and call volume category.
--         Order the results based on the rank.

-- Expected Output Columns:

--     hour: Formatted hour (e.g., '9 AM', '10 AM', ...).
--     call_count: Total number of calls in the hour.
--     max_calls_by_single_user: Maximum number of calls handled by a single user in the hour.
--     call_volume_category: Categorization of the hour as 'Peak Hour', 'Off-Peak Hour', or 'Quiet Hour'.

-- Additional Notes:

--     Ensure that all hours within the specified range (9 AM to 6 PM) are represented in the output, even if they have zero calls.

-- Desired Output

-- The desired output should look like this:
-- hour	call_count	max_calls_by_single_user	call_volume_category
-- 2 PM	7	2	Peak Hour
-- 3 PM	7	4	Off-Peak Hour
-- 10 AM	5	2	Off-Peak Hour
-- 12 PM	5	1	Off-Peak Hour
-- 1 PM	5	2	Quiet Hour
-- 9 AM	4	1	Quiet Hour
-- 5 PM	3	1	Quiet Hour
-- 4 PM	2	1	Quiet Hour
-- 6 PM	2	1	Quiet Hour
-- 11 AM	0	0	Quiet Hour

WITH hours_fill as (
  SELECT generate_series(9, 18) as hr
),
user_max_calls as(
  SELECT 
    c.username,
    TO_CHAR(MAKE_TIME(h.hr, 0, 0), 'FMHH12 AM') as hour,
    COUNT(c.*) as count_user
  FROM
    hours_fill h
  LEFT JOIN calls c
    ON EXTRACT(HOUR FROM c.called_time) = h.hr
    AND c.called_time >= '2023-12-14 09:00:00' 
    AND c.called_time < '2023-12-14 19:00:00'
  GROUP BY h.hr, c.username
  
)
SELECT 
  hour, 
  SUM(count_user)::int as call_count, 
  MAX(count_user) as max_calls_by_single_user,
  CASE
    WHEN  ROW_NUMBER() OVER(order by SUM(count_user)::int DESC, TO_TIMESTAMP(hour, 'HH12 AM')::time ASC) = 1 THEN 'Peak Hour'
    WHEN  ROW_NUMBER() OVER(order by SUM(count_user)::int DESC, TO_TIMESTAMP(hour, 'HH12 AM')::time ASC) IN (2, 3, 4) THEN 'Off-Peak Hour'
    ELSE 'Quiet Hour'
  END as call_volume_category
FROM user_max_calls 
GROUP BY  hour
ORDER BY call_count DESC, TO_TIMESTAMP(hour, 'HH12 AM')::time ASC


-- OR

select
  case when h < 12 then h || ' AM' when h = 12 then '12 PM' else h - 12 || ' PM' end as hour,
  count(id) as call_count,
  coalesce((select count(1) from unnest(array_agg(username)) as u where u is not null group by u order by 1 desc limit 1), 0) as max_calls_by_single_user,
  case row_number() over (order by count(*) desc, h)
    when 1 then 'Peak Hour'
    when 2 then 'Off-Peak Hour'
    when 3 then 'Off-Peak Hour'
    when 4 then 'Off-Peak Hour'
    else 'Quiet Hour'
  end as call_volume_category
from generate_series(9, 18) as t(h)
left join calls on extract(hour from called_time) = h and called_time between '2023-12-14 09:00:00' and '2023-12-14 19:00:00'
group by h
order by call_count desc, h