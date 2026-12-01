--
-- PostgreSQL database dump
--


-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

-- Started on 2026-12-01 07:29:18

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

DROP DATABASE IF EXISTS "r.stokolias";
--
-- TOC entry 5396 (class 1262 OID 107705)
-- Name: r.stokolias; Type: DATABASE; Schema: -; Owner: -
--

CREATE DATABASE "r.stokolias" WITH TEMPLATE = template0 ENCODING = 'UTF8';


\connect "r.stokolias"

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 2 (class 3079 OID 107706)
-- Name: btree_gist; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS btree_gist WITH SCHEMA public;


--
-- TOC entry 5397 (class 0 OID 0)
-- Dependencies: 2
-- Name: EXTENSION btree_gist; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION btree_gist IS 'support for indexing common datatypes in GiST';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 221 (class 1259 OID 108433)
-- Name: city; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.city (
    city_id bigint NOT NULL,
    name text NOT NULL,
    region text NOT NULL,
    CONSTRAINT ck_city_name CHECK ((length(btrim(name)) > 0)),
    CONSTRAINT ck_city_region CHECK ((length(btrim(region)) > 0))
);


--
-- TOC entry 220 (class 1259 OID 108432)
-- Name: city_city_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.city ALTER COLUMN city_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.city_city_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 232 (class 1259 OID 108559)
-- Name: departure; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.departure (
    departure_id bigint NOT NULL,
    tour_id bigint NOT NULL,
    period daterange NOT NULL,
    seats_total smallint NOT NULL,
    CONSTRAINT ck_departure_period CHECK (((NOT isempty(period)) AND lower_inc(period) AND (NOT upper_inc(period)))),
    CONSTRAINT ck_departure_seats CHECK (((seats_total >= 1) AND (seats_total <= 60)))
);


--
-- TOC entry 231 (class 1259 OID 108558)
-- Name: departure_departure_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.departure ALTER COLUMN departure_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.departure_departure_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 223 (class 1259 OID 108448)
-- Name: landmark; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.landmark (
    landmark_id bigint NOT NULL,
    city_id bigint NOT NULL,
    name text NOT NULL,
    category text NOT NULL,
    built_year smallint NOT NULL,
    height_m numeric(5,1),
    is_unesco boolean DEFAULT false NOT NULL,
    avg_visit_minutes smallint NOT NULL,
    CONSTRAINT ck_landmark_built_year CHECK (((built_year >= 400) AND (built_year <= 2100))),
    CONSTRAINT ck_landmark_category CHECK ((category = ANY (ARRAY['крепость'::text, 'храм'::text, 'монастырь'::text, 'музей'::text, 'дворцовый комплекс'::text, 'башня'::text, 'небоскрёб'::text, 'мемориал'::text, 'спортивный комплекс'::text]))),
    CONSTRAINT ck_landmark_height CHECK (((height_m IS NULL) OR (height_m > (0)::numeric))),
    CONSTRAINT ck_landmark_visit CHECK (((avg_visit_minutes >= 10) AND (avg_visit_minutes <= 600)))
);


--
-- TOC entry 222 (class 1259 OID 108447)
-- Name: landmark_landmark_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.landmark ALTER COLUMN landmark_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.landmark_landmark_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 230 (class 1259 OID 108538)
-- Name: review; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.review (
    review_id bigint NOT NULL,
    landmark_id bigint NOT NULL,
    author_name text NOT NULL,
    rating smallint NOT NULL,
    visited_on date NOT NULL,
    comment text,
    CONSTRAINT ck_review_author CHECK ((length(btrim(author_name)) > 0)),
    CONSTRAINT ck_review_comment CHECK (((comment IS NULL) OR (length(btrim(comment)) > 0))),
    CONSTRAINT ck_review_rating CHECK (((rating >= 1) AND (rating <= 5)))
);


--
-- TOC entry 229 (class 1259 OID 108537)
-- Name: review_review_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.review ALTER COLUMN review_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.review_review_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 225 (class 1259 OID 108475)
-- Name: ticket; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ticket (
    ticket_id bigint NOT NULL,
    landmark_id bigint NOT NULL,
    visitor_type text NOT NULL,
    price_rub numeric(8,2) NOT NULL,
    CONSTRAINT ck_ticket_price CHECK ((price_rub >= (0)::numeric)),
    CONSTRAINT ck_ticket_visitor CHECK ((visitor_type = ANY (ARRAY['взрослый'::text, 'льготный'::text])))
);


--
-- TOC entry 224 (class 1259 OID 108474)
-- Name: ticket_ticket_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.ticket ALTER COLUMN ticket_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.ticket_ticket_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 227 (class 1259 OID 108496)
-- Name: tour; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tour (
    tour_id bigint NOT NULL,
    title text NOT NULL,
    duration_days smallint NOT NULL,
    price_rub numeric(10,2) NOT NULL,
    season text NOT NULL,
    max_group_size smallint DEFAULT 20 NOT NULL,
    CONSTRAINT ck_tour_duration CHECK (((duration_days >= 1) AND (duration_days <= 30))),
    CONSTRAINT ck_tour_group CHECK (((max_group_size >= 1) AND (max_group_size <= 60))),
    CONSTRAINT ck_tour_price CHECK ((price_rub >= (0)::numeric)),
    CONSTRAINT ck_tour_season CHECK ((season = ANY (ARRAY['лето'::text, 'зима'::text, 'круглый год'::text])))
);


--
-- TOC entry 228 (class 1259 OID 108516)
-- Name: tour_landmark; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tour_landmark (
    tour_id bigint NOT NULL,
    landmark_id bigint NOT NULL,
    visit_order smallint NOT NULL,
    CONSTRAINT ck_tour_landmark_order CHECK ((visit_order > 0))
);


--
-- TOC entry 226 (class 1259 OID 108495)
-- Name: tour_tour_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.tour ALTER COLUMN tour_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.tour_tour_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 5379 (class 0 OID 108433)
-- Dependencies: 221
-- Data for Name: city; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.city (city_id, name, region) FROM stdin;
1	Москва	Москва
2	Санкт-Петербург	Санкт-Петербург
3	Петергоф	Санкт-Петербург
4	Казань	Татарстан
5	Волгоград	Волгоградская область
6	Великий Новгород	Новгородская область
7	Суздаль	Владимирская область
8	Сергиев Посад	Московская область
9	Дербент	Дагестан
10	Сочи	Краснодарский край
11	Иркутск	Иркутская область
12	Екатеринбург	Свердловская область
13	Нижний Новгород	Нижегородская область
14	Калининград	Калининградская область
\.


--
-- TOC entry 5390 (class 0 OID 108559)
-- Dependencies: 232
-- Data for Name: departure; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.departure (departure_id, tour_id, period, seats_total) FROM stdin;
1	1	[2027-06-12,2027-06-15)	20
2	1	[2027-05-01,2027-05-04)	20
3	2	[2027-07-04,2027-07-08)	25
4	2	[2027-06-20,2027-06-24)	25
5	3	[2027-07-10,2027-07-11)	30
6	4	[2027-08-02,2027-08-09)	16
7	5	[2027-05-15,2027-05-18)	22
8	6	[2027-05-22,2027-05-24)	18
9	10	[2027-09-05,2027-09-10)	15
10	11	[2027-03-12,2027-03-15)	25
11	14	[2027-10-02,2027-10-07)	20
12	15	[2027-01-08,2027-01-11)	20
\.


--
-- TOC entry 5381 (class 0 OID 108448)
-- Dependencies: 223
-- Data for Name: landmark; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.landmark (landmark_id, city_id, name, category, built_year, height_m, is_unesco, avg_visit_minutes) FROM stdin;
1	1	Останкинская телебашня	башня	1967	540.0	f	90
2	1	Храм Христа Спасителя	храм	2000	103.0	f	60
3	1	Колокольня Ивана Великого	башня	1508	81.0	t	60
4	1	Собор Василия Блаженного	храм	1561	65.0	t	40
5	1	Московский Кремль	крепость	1495	\N	t	180
6	2	Лахта Центр	небоскрёб	2019	462.0	f	90
7	2	Спас на Крови	храм	1907	81.0	t	60
8	2	Петропавловская крепость	крепость	1703	\N	t	120
9	2	Исаакиевский собор	храм	1858	101.5	t	90
10	2	Государственный Эрмитаж	музей	1762	\N	t	240
11	3	Большой дворец в Петергофе	дворцовый комплекс	1714	\N	t	300
12	4	Казанский кремль	крепость	1556	\N	t	150
13	5	Мамаев курган	мемориал	1967	85.0	f	120
14	6	Софийский собор	храм	1050	\N	t	60
15	7	Спасо-Евфимиев монастырь	монастырь	1352	\N	t	90
16	8	Троице-Сергиева лавра	монастырь	1337	\N	t	180
17	9	Цитадель Нарын-Кала	крепость	550	\N	t	90
18	10	Олимпийский парк	спортивный комплекс	2014	\N	f	120
19	11	Спасская церковь	храм	1710	\N	f	30
20	12	Ельцин Центр	музей	2015	\N	f	150
21	13	Нижегородский кремль	крепость	1515	\N	f	90
\.


--
-- TOC entry 5388 (class 0 OID 108538)
-- Dependencies: 230
-- Data for Name: review; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.review (review_id, landmark_id, author_name, rating, visited_on, comment) FROM stdin;
1	1	Ольга Д.	3	2026-10-01	Долгая очередь
2	1	Никита Ф.	4	2026-09-12	Обзорная площадка стоит своих денег
3	2	Сергей Р.	4	2026-03-03	\N
4	2	Дарья М.	5	2026-04-18	Хороший вид со смотровой
5	3	Павел Н.	4	2026-08-21	\N
6	4	Елена В.	5	2026-07-02	\N
7	4	Олег Т.	5	2026-05-10	Внутри теснее, чем кажется
8	5	Марина Л.	5	2025-12-30	Ёлка и огни — красиво
9	5	Игорь С.	4	2026-06-14	\N
10	5	Анна К.	5	2026-05-09	Очень много истории, лучше идти с экскурсией
11	6	Ксения Я.	3	2026-10-20	\N
12	6	Антон Ш.	4	2026-10-14	Вид сверху отличный
13	7	Максим Ч.	5	2026-09-03	Мозаики поразили
14	8	Юлия Е.	5	2026-05-22	Пушечный выстрел в полдень впечатляет
15	8	Роман З.	4	2026-07-30	\N
16	9	Вера П.	4	2026-08-08	\N
17	9	Кирилл О.	5	2026-06-25	Колоннада — лучший вид на город
18	10	Алина Г.	4	2026-02-11	Много народа в зале импрессионистов
19	10	Виктор А.	5	2026-07-15	\N
20	10	Татьяна Б.	5	2026-06-20	За один день всё не обойти
21	11	Андрей Ц.	4	2026-08-17	\N
22	11	Людмила Х.	5	2026-07-04	Фонтаны — главное, ехать лучше на метеоре
23	12	Светлана И.	5	2026-06-02	\N
24	12	Ильдар Ю.	5	2026-05-30	Мечеть Кул-Шариф и Благовещенский собор рядом
25	13	Нина Ж.	5	2026-09-22	\N
26	13	Георгий У.	5	2026-05-09	Сильное впечатление
27	14	Артём К.	4	2026-07-12	\N
28	15	Галина Н.	5	2026-08-05	Колокольный звон в полдень
29	16	Владимир С.	5	2026-04-04	Много паломников, приезжайте с утра
30	17	Расул М.	5	2026-09-15	Вид на Каспий с верхней стены
31	18	Диана Л.	3	2026-02-20	Зимой почти пусто
32	19	Борис Т.	4	2026-07-25	\N
33	20	Полина В.	4	2026-03-14	Интересная экспозиция
34	21	Евгений Р.	4	2026-06-07	\N
\.


--
-- TOC entry 5383 (class 0 OID 108475)
-- Dependencies: 225
-- Data for Name: ticket; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.ticket (ticket_id, landmark_id, visitor_type, price_rub) FROM stdin;
1	1	льготный	900.00
2	1	взрослый	1500.00
3	2	взрослый	0.00
4	3	льготный	400.00
5	3	взрослый	1000.00
6	4	льготный	200.00
7	4	взрослый	800.00
8	5	льготный	300.00
9	5	взрослый	1000.00
10	6	льготный	1000.00
11	6	взрослый	1500.00
12	7	льготный	200.00
13	7	взрослый	400.00
14	8	льготный	400.00
15	8	взрослый	800.00
16	9	льготный	250.00
17	9	взрослый	500.00
18	10	льготный	400.00
19	10	взрослый	800.00
20	11	льготный	700.00
21	11	взрослый	1500.00
22	12	льготный	300.00
23	12	взрослый	600.00
24	13	взрослый	0.00
25	14	льготный	150.00
26	14	взрослый	300.00
27	15	льготный	250.00
28	15	взрослый	500.00
29	16	взрослый	0.00
30	17	льготный	200.00
31	17	взрослый	400.00
32	18	взрослый	0.00
33	19	льготный	50.00
34	19	взрослый	100.00
35	20	льготный	300.00
36	20	взрослый	600.00
37	21	взрослый	0.00
\.


--
-- TOC entry 5385 (class 0 OID 108496)
-- Dependencies: 227
-- Data for Name: tour; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.tour (tour_id, title, duration_days, price_rub, season, max_group_size) FROM stdin;
1	Золотой круг Москвы	3	24500.00	круглый год	20
2	Белые ночи Петербурга	4	32000.00	лето	25
3	Императорский Петергоф	1	6500.00	лето	30
4	Кремли России	7	69000.00	круглый год	16
5	Золотое кольцо	3	21000.00	круглый год	22
6	Казань за два дня	2	14500.00	круглый год	18
7	Москва и Петербург	6	58000.00	круглый год	20
8	Сталинградская память	2	11800.00	круглый год	24
9	Древняя Русь	4	27500.00	лето	18
10	Древний Дербент	5	38000.00	лето	15
11	Олимпийский Сочи	3	19500.00	круглый год	25
12	От Урала до Байкала	8	84000.00	лето	14
13	Небоскрёбы и башни	2	12900.00	круглый год	20
14	Храмы России	5	45000.00	круглый год	20
15	Зимняя сказка	3	23800.00	зима	20
16	Северная столица: новинки	2	15200.00	круглый год	20
\.


--
-- TOC entry 5386 (class 0 OID 108516)
-- Dependencies: 228
-- Data for Name: tour_landmark; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.tour_landmark (tour_id, landmark_id, visit_order) FROM stdin;
1	5	1
1	4	2
1	3	3
1	2	4
2	10	1
2	9	2
2	8	3
2	7	4
3	11	1
4	21	2
4	12	3
4	5	1
5	16	2
5	15	1
6	12	1
7	10	3
7	9	4
7	5	1
7	4	2
8	13	1
9	16	3
9	15	2
9	14	1
10	17	1
11	18	1
12	20	1
12	19	2
13	6	2
13	1	1
14	16	5
14	9	3
14	7	4
14	4	1
14	2	2
15	10	2
15	5	1
\.


--
-- TOC entry 5398 (class 0 OID 0)
-- Dependencies: 220
-- Name: city_city_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.city_city_id_seq', 15, true);


--
-- TOC entry 5399 (class 0 OID 0)
-- Dependencies: 231
-- Name: departure_departure_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.departure_departure_id_seq', 12, true);


--
-- TOC entry 5400 (class 0 OID 0)
-- Dependencies: 222
-- Name: landmark_landmark_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.landmark_landmark_id_seq', 21, true);


--
-- TOC entry 5401 (class 0 OID 0)
-- Dependencies: 229
-- Name: review_review_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.review_review_id_seq', 34, true);


--
-- TOC entry 5402 (class 0 OID 0)
-- Dependencies: 224
-- Name: ticket_ticket_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.ticket_ticket_id_seq', 37, true);


--
-- TOC entry 5403 (class 0 OID 0)
-- Dependencies: 226
-- Name: tour_tour_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.tour_tour_id_seq', 16, true);


--
-- TOC entry 5195 (class 2606 OID 108444)
-- Name: city city_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.city
    ADD CONSTRAINT city_pkey PRIMARY KEY (city_id);


--
-- TOC entry 5221 (class 2606 OID 108571)
-- Name: departure departure_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.departure
    ADD CONSTRAINT departure_pkey PRIMARY KEY (departure_id);


--
-- TOC entry 5223 (class 2606 OID 108573)
-- Name: departure ex_departure_no_overlap; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.departure
    ADD CONSTRAINT ex_departure_no_overlap EXCLUDE USING gist (tour_id WITH =, period WITH &&);


--
-- TOC entry 5201 (class 2606 OID 108466)
-- Name: landmark landmark_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.landmark
    ADD CONSTRAINT landmark_pkey PRIMARY KEY (landmark_id);


--
-- TOC entry 5214 (class 2606 OID 108524)
-- Name: tour_landmark pk_tour_landmark; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tour_landmark
    ADD CONSTRAINT pk_tour_landmark PRIMARY KEY (tour_id, landmark_id);


--
-- TOC entry 5219 (class 2606 OID 108552)
-- Name: review review_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.review
    ADD CONSTRAINT review_pkey PRIMARY KEY (review_id);


--
-- TOC entry 5205 (class 2606 OID 108487)
-- Name: ticket ticket_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ticket
    ADD CONSTRAINT ticket_pkey PRIMARY KEY (ticket_id);


--
-- TOC entry 5209 (class 2606 OID 108513)
-- Name: tour tour_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tour
    ADD CONSTRAINT tour_pkey PRIMARY KEY (tour_id);


--
-- TOC entry 5197 (class 2606 OID 108446)
-- Name: city uq_city_name; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.city
    ADD CONSTRAINT uq_city_name UNIQUE (name);


--
-- TOC entry 5203 (class 2606 OID 108468)
-- Name: landmark uq_landmark_name; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.landmark
    ADD CONSTRAINT uq_landmark_name UNIQUE (name);


--
-- TOC entry 5207 (class 2606 OID 108489)
-- Name: ticket uq_ticket_landmark_visitor; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ticket
    ADD CONSTRAINT uq_ticket_landmark_visitor UNIQUE (landmark_id, visitor_type);


--
-- TOC entry 5216 (class 2606 OID 108526)
-- Name: tour_landmark uq_tour_landmark_order; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tour_landmark
    ADD CONSTRAINT uq_tour_landmark_order UNIQUE (tour_id, visit_order);


--
-- TOC entry 5211 (class 2606 OID 108515)
-- Name: tour uq_tour_title; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tour
    ADD CONSTRAINT uq_tour_title UNIQUE (title);


--
-- TOC entry 5224 (class 1259 OID 108583)
-- Name: ix_departure_tour_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_departure_tour_id ON public.departure USING btree (tour_id);


--
-- TOC entry 5198 (class 1259 OID 108579)
-- Name: ix_landmark_city_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_landmark_city_id ON public.landmark USING btree (city_id);


--
-- TOC entry 5199 (class 1259 OID 108580)
-- Name: ix_landmark_unesco_year; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_landmark_unesco_year ON public.landmark USING btree (built_year) WHERE is_unesco;


--
-- TOC entry 5217 (class 1259 OID 108582)
-- Name: ix_review_landmark_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_review_landmark_id ON public.review USING btree (landmark_id);


--
-- TOC entry 5212 (class 1259 OID 108581)
-- Name: ix_tour_landmark_landmark_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_tour_landmark_landmark_id ON public.tour_landmark USING btree (landmark_id);


--
-- TOC entry 5230 (class 2606 OID 108574)
-- Name: departure fk_departure_tour; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.departure
    ADD CONSTRAINT fk_departure_tour FOREIGN KEY (tour_id) REFERENCES public.tour(tour_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5225 (class 2606 OID 108469)
-- Name: landmark fk_landmark_city; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.landmark
    ADD CONSTRAINT fk_landmark_city FOREIGN KEY (city_id) REFERENCES public.city(city_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5229 (class 2606 OID 108553)
-- Name: review fk_review_landmark; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.review
    ADD CONSTRAINT fk_review_landmark FOREIGN KEY (landmark_id) REFERENCES public.landmark(landmark_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5226 (class 2606 OID 108490)
-- Name: ticket fk_ticket_landmark; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ticket
    ADD CONSTRAINT fk_ticket_landmark FOREIGN KEY (landmark_id) REFERENCES public.landmark(landmark_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5227 (class 2606 OID 108532)
-- Name: tour_landmark fk_tour_landmark_landmark; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tour_landmark
    ADD CONSTRAINT fk_tour_landmark_landmark FOREIGN KEY (landmark_id) REFERENCES public.landmark(landmark_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5228 (class 2606 OID 108527)
-- Name: tour_landmark fk_tour_landmark_tour; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tour_landmark
    ADD CONSTRAINT fk_tour_landmark_tour FOREIGN KEY (tour_id) REFERENCES public.tour(tour_id) ON UPDATE CASCADE ON DELETE CASCADE;


-- Completed on 2026-12-01 07:29:18

--
-- PostgreSQL database dump complete
--


