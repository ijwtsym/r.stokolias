-- Во сколько обойдётся вход? Для каждого города: сколько в нём объектов и сколько стоят взрослые билеты на все объекты вместе. Город без объектов остаётся в списке с нулями.
select c.name as city,
       count(l.landmark_id)                  as landmarks,
       coalesce(sum(t.price_rub), 0)         as adult_tickets_total
from city as c
left join landmark as l using (city_id)
left join ticket   as t on t.landmark_id = l.landmark_id
                       and t.visitor_type = 'взрослый'
group by c.city_id, c.name
order by landmarks desc, c.name;
