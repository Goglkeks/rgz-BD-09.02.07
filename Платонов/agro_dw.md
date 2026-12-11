# Пояснительная записка к реализации аналитического хранилища данных «Агрохолдинг» (схема «Звезда», ПР № 20)

Данный документ содержит подробный разбор SQL-скриптов проектирования и наполнения аналитической базы данных (`agro_dw`) в СУБД **PostgreSQL 16**, выполненного в рамках расчётно-графической работы (задачи Участника 4).

---

## 1. Архитектура хранилища (Схема «Звезда»)

Для аналитической обработки данных (OLAP) в предметной области **«Агрохолдинг»** применена многомерная модель проектирования — **схема «звезда» (Star Schema)**. Она состоит из одной центральной таблицы фактов (`fact_harvest`) и трёх денормализованных таблиц измерений (`dim_branch`, `dim_crop`, `dim_date`), связанных через внешние ключи (`FOREIGN KEY`).

### 1.1. Таблица измерения: Филиалы (`dim_branch`)

Хранит справочную информацию о структурных подразделениях агрохолдинга.

```sql
CREATE TABLE dim_branch (
    branch_key SERIAL PRIMARY KEY,
    branch_id INT UNIQUE NOT NULL,
    branch_name VARCHAR(100) NOT NULL,
    region VARCHAR(100) NOT NULL,
    head_director VARCHAR(150) NOT NULL
);
```

* **`branch_key` (`SERIAL PRIMARY KEY`)** — суррогатный первичный ключ хранилища. Обеспечивает независимость аналитической витрины от внутренних идентификаторов операционной базы (OLTP) и ускоряет операции соединения (`JOIN`).
* **`branch_id` (`INT UNIQUE NOT NULL`)** — бизнес-ключ (естественный идентификатор филиала из основной БД `company_db`). Ограничение `UNIQUE` исключает дублирование филиалов при загрузке данных.
* **`branch_name`, `region`, `head_director` (`VARCHAR ... NOT NULL`)** — описательные атрибуты (название подразделения, регион расположения и ФИО руководителя), используемые для группировки и фильтрации в отчётах.

### 1.2. Таблица измерения: Сельхозкультуры (`dim_crop`)

Хранит номенклатуру выращиваемых культур и их агрономические характеристики.

```sql
CREATE TABLE dim_crop (
    crop_key SERIAL PRIMARY KEY,
    crop_id INT UNIQUE NOT NULL,
    crop_name VARCHAR(100) NOT NULL,
    variety VARCHAR(100) NOT NULL,
    purpose VARCHAR(50) NOT NULL
);
```

* **`crop_key` (`SERIAL PRIMARY KEY`)** — суррогатный первичный ключ измерения.
* **`crop_id` (`INT UNIQUE NOT NULL`)** — естественный ключ культуры из основной системы учёта.
* **`crop_name`, `variety`, `purpose`** — наименование культуры (например, *Пшеница озимая*), сорт (*Безостая 100*) и целевое назначение (*Продовольственная*, *Кормовая*, *Масличная* и др.).

### 1.3. Таблица измерения: Календарь (`dim_date`)

Специализированное временное измерение, позволяющее строить срезы по годам, кварталам, месяцам и дням недели без затрат на вычисление функций даты во время выполнения тяжёлых аналитических запросов.

```sql
CREATE TABLE dim_date (
    date_key INT PRIMARY KEY,
    full_date DATE UNIQUE NOT NULL,
    year INT NOT NULL,
    quarter INT NOT NULL,
    month INT NOT NULL,
    day_name VARCHAR(20) NOT NULL,
    month_name VARCHAR(20) NOT NULL
);
```

* **`date_key` (`INT PRIMARY KEY`)** — «умный» целочисленный ключ формата `ГГГГММДД` (например, `20250715`). Занимает меньше памяти, чем тип `DATE`, и обеспечивает максимально быстрое индексирование.
* **`full_date` (`DATE UNIQUE NOT NULL`)** — точная календарная дата.
* **`year`, `quarter`, `month`, `day_name`, `month_name`** — заранее вычисленные компоненты даты для мгновенной группировки отчётов.

### 1.4. Таблица фактов: Сбор урожая и затраты (`fact_harvest`)

Центральная таблица схемы «звезда», фиксирующая количественные показатели (метрики) уборочной кампании и ссылающаяся на все три измерения.

```sql
CREATE TABLE fact_harvest (
    harvest_id SERIAL PRIMARY KEY,
    branch_key INT NOT NULL REFERENCES dim_branch(branch_key),
    crop_key INT NOT NULL REFERENCES dim_crop(crop_key),
    date_key INT NOT NULL REFERENCES dim_date(date_key),
    area_hectares NUMERIC(10, 2) NOT NULL CHECK (area_hectares > 0),
    harvest_tons NUMERIC(12, 2) NOT NULL CHECK (harvest_tons >= 0),
    expenses NUMERIC(12, 2) NOT NULL CHECK (expenses > 0)
);
```

* **`harvest_id` (`SERIAL PRIMARY KEY`)** — уникальный идентификатор записи факта.
* **`branch_key`, `crop_key`, `date_key` (`REFERENCES ...`)** — внешние ключи, связывающие каждый факт уборки с конкретным филиалом, культурой и датой. Гарантируют ссылочную целостность данных.
* **`area_hectares` (`CHECK (area_hectares > 0)`)** — убранная площадь в гектарах (строго положительное число).
* **`harvest_tons` (`CHECK (harvest_tons >= 0)`)** — валовой сбор урожая в тоннах (неотрицательное значение с точностью до сотых).
* **`expenses` (`CHECK (expenses > 0)`)** — производственные затраты на проведение работ в рублях (строго положительное значение).

---

## 2. Наполнение справочников и генерация данных

### 2.1. Заполнение таблиц филиалов и культур

С помощью стандартного оператора `INSERT INTO ... VALUES` в базу вносятся исходные справочные записи:
* **5 филиалов** агрохолдинга в различных регионах России (`branch_id` 101–105).
* **6 видов сельхозкультур** с указанием сортов и назначения (`crop_id` 201–206).

### 2.2. Автоматическая генерация календаря на 2025 год (365 дней)

Вместо ручного ввода 365 строк используется встроенная табличная функция PostgreSQL `GENERATE_SERIES`:

```sql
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
```

**Как работает запрос:**
1. `GENERATE_SERIES('2025-01-01'::DATE, '2025-12-31'::DATE, '1 day'::INTERVAL)` генерирует непрерывную последовательность из **365 дат** (так как 2025 год не високосный).
2. `TO_CHAR(d, 'YYYYMMDD')::INT` преобразует каждую дату в целое число вида `20250101` для первичного ключа `date_key`.
3. `EXTRACT(...)` извлекает числовые значения года, квартала (1–4) и месяца (1–12).
4. `TRIM(TO_CHAR(d, 'Day'))` и `TRIM(TO_CHAR(d, 'Month'))` получают текстовые названия дня недели и месяца, а функция `TRIM` удаляет лишние пробелы, которые PostgreSQL по умолчанию добавляет при форматировании строк фиксированной длины.

### 2.3. Генерация 200 записей в таблицу фактов (`fact_harvest`)

Для имитации реальной уборочной кампании и проверки аналитических запросов таблица фактов наполняется 200 синтетическими записями:

```sql
INSERT INTO fact_harvest (branch_key, crop_key, date_key, area_hectares, harvest_tons, expenses)
SELECT
    (FLOOR(RANDOM() * 5) + 1)::INT AS branch_key,
    (FLOOR(RANDOM() * 6) + 1)::INT AS crop_key,
    TO_CHAR(('2025-07-01'::DATE + (FLOOR(RANDOM() * 120)::INT)), 'YYYYMMDD')::INT AS date_key,
    ROUND((RANDOM() * 450 + 50)::NUMERIC, 2) AS area_hectares,
    ROUND((RANDOM() * 1800 + 100)::NUMERIC, 2) AS harvest_tons,
    ROUND((RANDOM() * 900000 + 150000)::NUMERIC, 2) AS expenses
FROM GENERATE_SERIES(1, 200);
```

**Разбор формул генерации:**
* **`GENERATE_SERIES(1, 200)`** — формирует ровно **200 строк** (в соответствии с требованиями контрольной проверки РГР).
* **`(FLOOR(RANDOM() * 5) + 1)::INT`** — выбирает случайный ключ филиала от `1` до `5` (существующие записи в `dim_branch`).
* **`(FLOOR(RANDOM() * 6) + 1)::INT`** — выбирает случайный ключ культуры от `1` до `6` (существующие записи в `dim_crop`).
* **`'2025-07-01'::DATE + (FLOOR(RANDOM() * 120)::INT)`** — генерирует случайную дату в пределах 120 дней начиная с 1 июля 2025 года (период активной уборочной страды: июль — октябрь) и переводит её в формат ключа `date_key` (`YYYYMMDD`), гарантируя совпадение с календарём `dim_date`.
* **`ROUND((RANDOM() * 450 + 50)::NUMERIC, 2)`** — генерирует площадь участка в диапазоне от `50.00` до `500.00` га с округлением до 2 знаков после запятой.
* **`ROUND((RANDOM() * 1800 + 100)::NUMERIC, 2)`** — генерирует объём собранного урожая в диапазоне от `100.00` до `1900.00` тонн.
* **`ROUND((RANDOM() * 900000 + 150000)::NUMERIC, 2)`** — генерирует сумму затрат от `150 000.00` до `1 050 000.00` руб.
