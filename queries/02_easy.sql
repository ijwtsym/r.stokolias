-- Пять самых высоких достопримечательностей. Объекты, у которых высота неизвестна (NULL), в рейтинг не попадают.
select name, height_m
from landmark
where height_m is not null
order by height_m desc, name
limit 5;
