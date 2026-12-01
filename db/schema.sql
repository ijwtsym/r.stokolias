-- Курсовая по базам данных: «Достопримечательности России»
-- PostgreSQL 18, кодировка UTF-8

create extension if not exists btree_gist;

create table city (
    city_id bigint generated always as identity primary key,
    name    text not null,
    region  text not null,

    constraint uq_city_name unique (name),
    constraint ck_city_name check (length(btrim(name)) > 0),
    constraint ck_city_region check (length(btrim(region)) > 0)
);

create table landmark (
    landmark_id       bigint generated always as identity primary key,
    city_id           bigint   not null,
    name              text     not null,
    category          text     not null,
    built_year        smallint not null,
    height_m          numeric(5,1),
    is_unesco         boolean  not null default false,
    avg_visit_minutes smallint not null,

    constraint uq_landmark_name unique (name),
    constraint ck_landmark_category check (category in
        ('крепость','храм','монастырь','музей','дворцовый комплекс',
         'башня','небоскрёб','мемориал','спортивный комплекс')),
    constraint ck_landmark_built_year check (built_year between 400 and 2100),
    constraint ck_landmark_height check (height_m is null or height_m > 0),
    constraint ck_landmark_visit check (avg_visit_minutes between 10 and 600),
    constraint fk_landmark_city
        foreign key (city_id) references city (city_id)
        on delete restrict on update cascade
);

create table ticket (
    ticket_id    bigint generated always as identity primary key,
    landmark_id  bigint        not null,
    visitor_type text          not null,
    price_rub    numeric(8,2)  not null,

    constraint uq_ticket_landmark_visitor unique (landmark_id, visitor_type),
    constraint ck_ticket_visitor check (visitor_type in ('взрослый','льготный')),
    constraint ck_ticket_price check (price_rub >= 0),
    constraint fk_ticket_landmark
        foreign key (landmark_id) references landmark (landmark_id)
        on delete cascade on update cascade
);

create table tour (
    tour_id        bigint generated always as identity primary key,
    title          text          not null,
    duration_days  smallint      not null,
    price_rub      numeric(10,2) not null,
    season         text          not null,
    max_group_size smallint      not null default 20,

    constraint uq_tour_title unique (title),
    constraint ck_tour_duration check (duration_days between 1 and 30),
    constraint ck_tour_price check (price_rub >= 0),
    constraint ck_tour_season check (season in ('лето','зима','круглый год')),
    constraint ck_tour_group check (max_group_size between 1 and 60)
);

create table tour_landmark (
    tour_id     bigint   not null,
    landmark_id bigint   not null,
    visit_order smallint not null,

    constraint pk_tour_landmark primary key (tour_id, landmark_id),
    constraint uq_tour_landmark_order unique (tour_id, visit_order),
    constraint ck_tour_landmark_order check (visit_order > 0),
    constraint fk_tour_landmark_tour
        foreign key (tour_id) references tour (tour_id)
        on delete cascade on update cascade,
    constraint fk_tour_landmark_landmark
        foreign key (landmark_id) references landmark (landmark_id)
        on delete restrict on update cascade
);

create table review (
    review_id   bigint generated always as identity primary key,
    landmark_id bigint   not null,
    author_name text     not null,
    rating      smallint not null,
    visited_on  date     not null,
    comment     text,

    constraint ck_review_rating check (rating between 1 and 5),
    constraint ck_review_author check (length(btrim(author_name)) > 0),
    constraint ck_review_comment check (comment is null or length(btrim(comment)) > 0),
    constraint fk_review_landmark
        foreign key (landmark_id) references landmark (landmark_id)
        on delete cascade on update cascade
);

create table departure (
    departure_id bigint generated always as identity primary key,
    tour_id      bigint    not null,
    period       daterange not null,
    seats_total  smallint  not null,

    constraint ck_departure_period
        check (not isempty(period) and lower_inc(period) and not upper_inc(period)),
    constraint ck_departure_seats check (seats_total between 1 and 60),
    constraint fk_departure_tour
        foreign key (tour_id) references tour (tour_id)
        on delete cascade on update cascade,
    constraint ex_departure_no_overlap
        exclude using gist (tour_id with =, period with &&)
);

-- индексы под внешние ключи и запросы
-- для ticket(landmark_id) отдельный индекс не нужен: его обслуживает uq_ticket_landmark_visitor
create index ix_landmark_city_id on landmark (city_id);
create index ix_landmark_unesco_year on landmark (built_year) where is_unesco;
create index ix_tour_landmark_landmark_id on tour_landmark (landmark_id);
create index ix_review_landmark_id on review (landmark_id);
create index ix_departure_tour_id on departure (tour_id);
