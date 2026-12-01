-- Туры стоимостью от 20 000 рублей: название, длительность и цена, сначала самые дорогие.
select title, duration_days, price_rub
from tour
where price_rub >= 20000
order by price_rub desc, title;
