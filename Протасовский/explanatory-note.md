# База данных агропредприятия

SQL-проект с 55 запросами к базе данных PostgreSQL агропредприятия: выборки, фильтрация, сортировка, агрегатные функции, соединения таблиц и подзапросы.

## Структура базы данных

| Таблица | Столбцы | Назначение |
| :--- | :--- | :--- |
| `branches` | `branch_id`, `branch_name`, `region`, `head_director` | Филиалы |
| `employees` | `employee_id`, `branch_id`, `full_name`, `position`, `hire_date` | Сотрудники |
| `fields` | `field_id`, `branch_id`, `cadastral_number`, `area_hectares`, `soil_type` | Поля |
| `machinery` | `machine_id`, `branch_id`, `model`, `machine_type`, `gps_tracker_id` | Сельхозтехника |
| `animals` | `animal_id`, `farm_id`, `ear_tag`, `species`, `breed`, `birth_date`, `weight_kg`, `health_status` | Животные |
| `agro_operations` | `operation_id`, `field_id`, `crop_id`, `machine_id`, `employee_id`, `operation_type`, `operation_date` | Агротехнические операции |

### Связи между таблицами

- `employees`, `fields`, `machinery` ссылаются на `branches` по `branch_id`
- `agro_operations` ссылается на `fields` по `field_id`
- `agro_operations` ссылается на `machinery` по `machine_id`
- `agro_operations` ссылается на `employees` по `employee_id`

## Содержание работы

### 1. Выборки, WHERE, сортировка и собственные запросы
**ПР 11, СР 2, 3, 6**

| № | Запрос | Ключевые конструкции |
| :--- | :--- | :--- |
| 1–4 | Базовые выборки `SELECT` и `LIMIT 5` | `SELECT *`, `LIMIT` |
| 5–10 | Шесть запросов с `WHERE` | `>`, `IN`, `AND`, `>=` |
| 11–13 | Сортировка `ORDER BY` по нескольким полям | `ORDER BY ... ASC/DESC` |
| 14–23 | Десять собственных запросов | `DISTINCT`, `LIKE`, `BETWEEN`, `IS NOT NULL`, `CASE`, `AGE`, `EXTRACT`, `ROUND` |

### 2. Агрегатные функции
**ПР 12, СР 5**

| № | Запрос | Ключевые конструкции |
| :--- | :--- | :--- |
| 24 | `fields`: сводка по всем полям | `COUNT`, `SUM`, `AVG`, `MIN`, `MAX`, `OR` |
| 25 | `animals`: группировка по виду | `GROUP BY`, `STRING_AGG` |
| 26 | `employees`: по филиалам | `GROUP BY`, `MIN`/`MAX` дат, `STRING_AGG` |
| 27 | `machinery`: разница `COUNT(*)` и `COUNT(столбец)` | `COUNT(DISTINCT ...)`, `STRING_AGG` |
| 28 | `agro_operations`: по исполнителям | `HAVING`, `OR` |
| 29 | `branches`: побитовое И | `&`, `OR` |
| 30 | `branches`: сводка по побитовому И | `GROUP BY`, `&`, `STRING_AGG` |

### 3. Соединения таблиц JOIN
**ПР 13**

| № | Запрос | Тип соединения |
| :--- | :--- | :--- |
| 31–35 | Пять запросов | `INNER JOIN` |
| 36–40 | Пять запросов | `LEFT JOIN` |
| 41–43 | Три соединения трёх таблиц | `INNER JOIN` × 2 |

### 4. Подзапросы
**ПР 14, СР 9**

| № | Запрос | Тип подзапроса |
| :--- | :--- | :--- |
| 44–46 | Три подзапроса в `WHERE` | Скалярный подзапрос |
| 47–49 | Три подзапроса с `IN` | `IN` + `HAVING` |
| 50–52 | Три подзапроса в `FROM` | Временная таблица |
| 53–55 | Три коррелированных подзапроса | Коррелированный подзапрос |

### 5. Тренажёр pgexercises.com, раздел Basic
**СР 9**

Упражнения выполнены на учебной базе клуба (`cd.facilities`, `cd.members`, `cd.bookings`).
Решения 12 упражнений — в файле [`pgexercises_basic.sql`](pgexercises_basic.sql): простые выборки, фильтрация, поиск по шаблону, `CASE`, работа с датами, `DISTINCT`, `UNION`, агрегатные функции.

## Файлы проекта

| Файл | Описание |
| :--- | :--- |
| `pgexercises_basic.sql` | Решения 12 упражнений раздела Basic (pgexercises.com) |

## Требования

- PostgreSQL
- Клиент для работы с БД: `psql`, pgAdmin, DBeaver и т.п.