-- Сколько стоят входные билеты и сколько времени занимает осмотр в каждом туре? Для туров с остановками показать число остановок, сумму взрослых билетов, время осмотра в часах и долю билетов в цене тура.
select tr.title,
       count(*)                                  as stops,
       sum(t.price_rub)                          as tickets_total,
       round(sum(l.avg_visit_minutes) / 60.0, 1) as visit_hours,
       round(100 * sum(t.price_rub) / tr.price_rub, 1) as tickets_pct_of_tour
from tour as tr
join tour_landmark as tl using (tour_id)
join landmark as l using (landmark_id)
join ticket as t on t.landmark_id = l.landmark_id
                and t.visitor_type = 'взрослый'
group by tr.tour_id, tr.title, tr.price_rub
order by tickets_total desc, tr.title;
