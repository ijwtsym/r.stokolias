-- Сколько переездов между городами в каждом туре? Переездом считается смена города у соседних остановок по порядку посещения.
with route as (
    select tl.tour_id, tl.visit_order, l.city_id,
           lag(l.city_id) over (partition by tl.tour_id order by tl.visit_order) as prev_city_id
    from tour_landmark as tl
    join landmark as l using (landmark_id)
)
select t.title,
       count(*) as stops,
       count(*) filter (where r.prev_city_id is not null
                          and r.prev_city_id <> r.city_id) as transfers
from route as r
join tour as t using (tour_id)
group by t.tour_id, t.title
order by transfers desc, t.title;
