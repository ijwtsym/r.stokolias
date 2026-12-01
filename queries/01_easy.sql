-- Какие объекты из списка ЮНЕСКО построены до 1600 года? Показать название, категорию и год, от старых к новым.
select name, category, built_year
from landmark
where is_unesco
  and built_year < 1600
order by built_year, name;
