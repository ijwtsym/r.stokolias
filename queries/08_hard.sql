-- Рейтинг достопримечательностей внутри каждого региона по средней оценке. Берём только объекты, у которых есть отзывы.
with rated as (
    select l.landmark_id, l.name, c.region,
           round(avg(r.rating), 2) as avg_rating
    from landmark as l
    join city   as c using (city_id)
    join review as r using (landmark_id)
    group by l.landmark_id, l.name, c.region
)
select region, name, avg_rating,
       rank() over (partition by region order by avg_rating desc) as place_in_region
from rated
order by region, place_in_region, name;
