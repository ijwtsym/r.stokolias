-- Цена за день тура и отличие от средней цены за день в том же сезоне. Какие туры заметно дороже обычного для своего сезона?
with per_day as (
    select title, season,
           round(price_rub / duration_days, 2) as price_per_day
    from tour
)
select title, season, price_per_day,
       round(avg(price_per_day) over (partition by season), 2)                  as season_avg,
       round(price_per_day - avg(price_per_day) over (partition by season), 2) as diff
from per_day
order by diff desc, title;
