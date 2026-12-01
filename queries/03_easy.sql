-- Что можно успеть осмотреть быстро? Объекты, на которые нужно не больше полутора часов, от самых коротких.
select name, category, avg_visit_minutes
from landmark
where avg_visit_minutes <= 90
order by avg_visit_minutes, name;
