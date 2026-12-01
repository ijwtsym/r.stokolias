-- Средняя оценка посетителей и число отзывов по каждой достопримечательности, у которой не меньше двух отзывов.
select l.name,
       count(r.review_id)      as reviews,
       round(avg(r.rating), 2) as avg_rating
from landmark as l
join review as r using (landmark_id)
group by l.landmark_id, l.name
having count(r.review_id) >= 2
order by avg_rating desc, reviews desc, l.name;
