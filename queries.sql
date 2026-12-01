-- Задание: запросы к демонстрационной базе «Авиаперевозки»
-- PostgreSQL 17.6, дамп demo-20250901-3m.sql.gz (PostgresPro 2025-09-01, 91 день)

-- 1) Информация об аэропортах в городе Москве
SELECT * FROM bookings.airports_data
WHERE city->>'ru' = 'Москва';

-- 2) Все самолёты модели Aerobus, отсортированные по дальности
--    В дампе 2025-09-01 английское название модели — Airbus, русское — «Аэробус»,
--    поэтому LIKE 'Aerobus%' не находит строк; ниже — вариант, который действительно работает.
SELECT * FROM bookings.airplanes_data
WHERE model->>'ru' LIKE 'Аэробус%'
ORDER BY range;

-- 3) Последние 20 полётов со статусом Arrived и названием аэропорта отправления
--    Важно: в версии дампа 2025-09-01 таблица routes темпоральная (PK: route_no + validity),
--    поэтому одного JOIN по route_no недостаточно — иначе каждый рейс дублируется
--    по числу периодов действия маршрута. Период проверяется условием validity @> scheduled_departure.
SELECT
    r.route_no,
    r.departure_airport,
    r.arrival_airport,
    a.airport_name->>'ru' AS departure_airport_name,
    f.actual_arrival
FROM bookings.flights AS f
JOIN bookings.routes AS r
    ON r.route_no = f.route_no
   AND r.validity @> f.scheduled_departure
JOIN bookings.airports_data AS a
    ON a.airport_code = r.departure_airport
WHERE f.status = 'Arrived'
ORDER BY f.actual_arrival DESC
LIMIT 20;
