INSERT INTO dim_branch (branch_id, branch_name, region, head_director) VALUES
    (101, 'Филиал «Сибирский колос»', 'Новосибирская область', 'Петров А.В.'),
    (102, 'Филиал «Алтайская нива»', 'Алтайский край', 'Смирнов И.Н.'),
    (103, 'Филиал «Кубанский рассвет»', 'Краснодарский край', 'Коваленко С.П.'),
    (104, 'Филиал «Черноземье-Агро»', 'Воронежская область', 'Морозов Д.Е.'),
    (105, 'Филиал «Уральские поля»', 'Челябинская область', 'Волков К.А.');

INSERT INTO dim_crop (crop_id, crop_name, variety, purpose) VALUES
    (201, 'Пшеница озимая', 'Безостая 100', 'Продовольственная'),
    (202, 'Пшеница яровая', 'Новосибирская 31', 'Продовольственная'),
    (203, 'Ячмень яровой', 'Ача', 'Кормовая'),
    (204, 'Подсолнечник', 'Енисей', 'Масличная'),
    (205, 'Кукуруза', 'Воронежская 158', 'Силосная'),
    (206, 'Рапс яровой', 'Юбилейный', 'Техническая');

INSERT INTO dim_date (date_key, full_date, year, quarter, month, day_name, month_name)
SELECT
    TO_CHAR(d, 'YYYYMMDD')::INT AS date_key,
    d::DATE AS full_date,
    EXTRACT(YEAR FROM d)::INT AS year,
    EXTRACT(QUARTER FROM d)::INT AS quarter,
    EXTRACT(MONTH FROM d)::INT AS month,
    TRIM(TO_CHAR(d, 'Day')) AS day_name,
    TRIM(TO_CHAR(d, 'Month')) AS month_name
FROM GENERATE_SERIES('2025-01-01'::DATE, '2025-12-31'::DATE, '1 day'::INTERVAL) AS d;

INSERT INTO fact_harvest (branch_key, crop_key, date_key, area_hectares, harvest_tons, expenses)
SELECT
    (FLOOR(RANDOM() * 5) + 1)::INT AS branch_key,
    (FLOOR(RANDOM() * 6) + 1)::INT AS crop_key,
    TO_CHAR(('2025-07-01'::DATE + (FLOOR(RANDOM() * 120)::INT)), 'YYYYMMDD')::INT AS date_key,
    ROUND((RANDOM() * 450 + 50)::NUMERIC, 2) AS area_hectares,
    ROUND((RANDOM() * 1800 + 100)::NUMERIC, 2) AS harvest_tons,
    ROUND((RANDOM() * 900000 + 150000)::NUMERIC, 2) AS expenses
FROM GENERATE_SERIES(1, 200);