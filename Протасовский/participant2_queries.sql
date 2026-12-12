-- ---- 1.1. Базовые выборки SELECT и LIMIT 5 ----

-- Запрос 1. Все данные таблицы филиалов
SELECT * FROM branches;

-- Запрос 2. Первые 5 сотрудников (LIMIT 5)
SELECT * FROM employees LIMIT 5;

-- Запрос 3. Первые 5 сотрудников: только ФИО, должность и дата приёма
SELECT full_name, position, hire_date
FROM employees
LIMIT 5;

-- Запрос 4. Первые 5 полей
SELECT * FROM fields LIMIT 5;

-- ---- 1.2. Шесть запросов с WHERE (операторы >, IN, AND) ----

-- Запрос 5. Поля площадью более 100 га (>)
SELECT field_id, cadastral_number, area_hectares
FROM fields
WHERE area_hectares > 100;

-- Запрос 6. Сотрудники с заданными номерами (IN)
SELECT employee_id, full_name, position
FROM employees
WHERE employee_id IN (1, 3, 5, 7, 9);

-- Запрос 7. Здоровые животные тяжелее 300 кг (AND)
SELECT animal_id, ear_tag, species, weight_kg, health_status
FROM animals
WHERE weight_kg > 300 AND health_status = 'Здоров';

-- Запрос 8. Техника филиалов 1-3 с номером больше 3 (IN + AND)
SELECT machine_id, model, machine_type, branch_id
FROM machinery
WHERE branch_id IN (1, 2, 3) AND machine_id > 3;

-- Запрос 9. Сотрудники филиалов 1-2, принятые после 2015 года (> + IN + AND)
SELECT full_name, position, hire_date, branch_id
FROM employees
WHERE hire_date > '2015-01-01' AND branch_id IN (1, 2);

-- Запрос 10. Операции с 2026 года на полях с номером больше 2 (>= + AND)
SELECT operation_id, field_id, operation_type, operation_date
FROM agro_operations
WHERE operation_date >= '2026-01-01' AND field_id > 2;

-- ---- 1.3. Сортировка ORDER BY по нескольким полям ----

-- Запрос 11. Сотрудники: по филиалу (возр.), затем по дате приёма (убыв.)
SELECT employee_id, full_name, branch_id, hire_date
FROM employees
ORDER BY branch_id ASC, hire_date DESC;

-- Запрос 12. Поля: по филиалу (возр.), затем по площади (убыв.)
SELECT field_id, branch_id, area_hectares
FROM fields
ORDER BY branch_id ASC, area_hectares DESC;

-- Запрос 13. Животные: по ферме, затем по весу (убыв.), затем по дате рождения
SELECT animal_id, farm_id, weight_kg, birth_date
FROM animals
ORDER BY farm_id ASC, weight_kg DESC, birth_date ASC;

-- ---- 1.4. Десять собственных запросов ----

-- Запрос 14. Уникальные должности сотрудников (DISTINCT)
SELECT DISTINCT position
FROM employees
ORDER BY position;

-- Запрос 15. Уникальные типы техники
SELECT DISTINCT machine_type
FROM machinery;

-- Запрос 16. Сотрудники, в фамилии которых есть «ов» (LIKE)
SELECT full_name, position
FROM employees
WHERE full_name LIKE '%ов%';

-- Запрос 17. Поля площадью от 50 до 200 га (BETWEEN)
SELECT field_id, area_hectares, soil_type
FROM fields
WHERE area_hectares BETWEEN 50 AND 200
ORDER BY area_hectares;

-- Запрос 18. Животные с биркой, рождённые до 2023 года (IS NOT NULL)
SELECT animal_id, ear_tag, birth_date
FROM animals
WHERE ear_tag IS NOT NULL AND birth_date < '2023-01-01';

-- Запрос 19. Площадь полей в гектарах и акрах (вычисляемый столбец)
SELECT field_id, area_hectares,
       ROUND(area_hectares * 2.471, 1) AS area_acres
FROM fields;

-- Запрос 20. Классификация полей по размеру (CASE)
SELECT field_id, area_hectares,
       CASE WHEN area_hectares >= 200 THEN 'крупное'
            WHEN area_hectares >= 100 THEN 'среднее'
            ELSE 'малое' END AS size_class
FROM fields
ORDER BY area_hectares DESC;

-- Запрос 21. Стаж сотрудников в годах (AGE, EXTRACT)
SELECT employee_id, full_name,
       EXTRACT(YEAR FROM AGE(CURRENT_DATE, hire_date)) AS years_work
FROM employees
ORDER BY years_work DESC;

-- Запрос 22. Техника с установленным GPS-трекером (IS NOT NULL)
SELECT machine_id, model, gps_tracker_id
FROM machinery
WHERE gps_tracker_id IS NOT NULL
ORDER BY model;

-- Запрос 23. Агрооперации весны-лета 2026 года (BETWEEN по датам)
SELECT operation_id, operation_type, operation_date
FROM agro_operations
WHERE operation_date BETWEEN '2026-04-01' AND '2026-06-30'
ORDER BY operation_date;

-- =====================================================================
-- 2. Агрегатные функции (ПР 12, СР 5)
-- =====================================================================

-- ---- Запросы к шести разным таблицам: COUNT, SUM, AVG, MIN, MAX, STRING_AGG, OR, & ----

-- Запрос 24. fields: COUNT, SUM, AVG, MIN, MAX и логическое OR
SELECT COUNT(*) AS fields_cnt,
       SUM(area_hectares) AS total_area,
       ROUND(AVG(area_hectares), 2) AS avg_area,
       MIN(area_hectares) AS min_area,
       MAX(area_hectares) AS max_area
FROM fields
WHERE area_hectares > 100 OR branch_id = 1;

-- Запрос 25. animals: группировка по виду, COUNT, AVG, MIN, MAX, STRING_AGG
SELECT species,
       COUNT(*) AS cnt,
       ROUND(AVG(weight_kg), 1) AS avg_weight,
       MIN(weight_kg) AS min_weight,
       MAX(weight_kg) AS max_weight,
       STRING_AGG(ear_tag, ', ' ORDER BY ear_tag) AS tags
FROM animals
GROUP BY species;

-- Запрос 26. employees: по филиалам, COUNT, MIN, MAX дат, STRING_AGG
SELECT branch_id,
       COUNT(*) AS emp_cnt,
       MIN(hire_date) AS first_hired,
       MAX(hire_date) AS last_hired,
       STRING_AGG(full_name, '; ' ORDER BY full_name) AS staff
FROM employees
GROUP BY branch_id
ORDER BY branch_id;

-- Запрос 27. machinery: разница COUNT(*) и COUNT(столбец), STRING_AGG
SELECT machine_type,
       COUNT(*) AS all_rows,
       COUNT(gps_tracker_id) AS with_gps,
       STRING_AGG(DISTINCT model, ', ') AS models
FROM machinery
GROUP BY machine_type;

-- Запрос 28. agro_operations: по исполнителям, COUNT, MIN, MAX, HAVING и OR
SELECT employee_id,
       COUNT(*) AS ops_cnt,
       COUNT(DISTINCT field_id) AS fields_cnt,
       MIN(operation_date) AS first_date,
       MAX(operation_date) AS last_date
FROM agro_operations
WHERE operation_date >= '2026-01-01' OR field_id < 3
GROUP BY employee_id
HAVING COUNT(*) >= 2;

-- Запрос 29. branches: побитовое И (&) совместно с OR
SELECT branch_id,
       branch_name,
       (branch_id & 1) AS bit_and_1,
       (branch_id & 3) AS bit_and_3
FROM branches
WHERE (branch_id & 1) = 1 OR branch_id > 5
ORDER BY branch_id;

-- Запрос 30. branches: сводка по результату побитового И
SELECT (branch_id & 1) AS odd_flag,
       COUNT(*) AS cnt,
       STRING_AGG(branch_name, ', ' ORDER BY branch_id) AS names
FROM branches
GROUP BY (branch_id & 1);

-- =====================================================================
-- 3. Соединения таблиц JOIN (ПР 13)
-- =====================================================================

-- ---- 3.1. Пять запросов INNER JOIN ----

-- Запрос 31. Сотрудники и их филиалы
SELECT e.full_name, e.position, b.branch_name
FROM employees e
INNER JOIN branches b ON e.branch_id = b.branch_id;

-- Запрос 32. Поля с названием филиала и регионом
SELECT f.cadastral_number, f.area_hectares, b.branch_name, b.region
FROM fields f
INNER JOIN branches b ON f.branch_id = b.branch_id
ORDER BY b.branch_name;

-- Запрос 33. Техника с филиалом
SELECT m.model, m.machine_type, b.branch_name
FROM machinery m
INNER JOIN branches b ON m.branch_id = b.branch_id;

-- Запрос 34. Агрооперации с кадастровым номером поля
SELECT ao.operation_id, ao.operation_type, ao.operation_date, f.cadastral_number
FROM agro_operations ao
INNER JOIN fields f ON ao.field_id = f.field_id
ORDER BY ao.operation_date;

-- Запрос 35. Агрооперации с исполнителем
SELECT ao.operation_type, ao.operation_date, e.full_name
FROM agro_operations ao
INNER JOIN employees e ON ao.employee_id = e.employee_id;

-- ---- 3.2. Пять запросов LEFT JOIN ----

-- Запрос 36. Количество полей в каждом филиале (включая филиалы без полей)
SELECT b.branch_name, COUNT(f.field_id) AS fields_cnt
FROM branches b
LEFT JOIN fields f ON b.branch_id = f.branch_id
GROUP BY b.branch_name
ORDER BY fields_cnt DESC;

-- Запрос 37. Количество единиц техники в каждом филиале
SELECT b.branch_name, COUNT(m.machine_id) AS machines_cnt
FROM branches b
LEFT JOIN machinery m ON b.branch_id = m.branch_id
GROUP BY b.branch_name
ORDER BY b.branch_name;

-- Запрос 38. Сотрудники, не участвовавшие ни в одной агрооперации
SELECT e.employee_id, e.full_name, ao.operation_id
FROM employees e
LEFT JOIN agro_operations ao ON e.employee_id = ao.employee_id
WHERE ao.operation_id IS NULL;

-- Запрос 39. Поля и число проведённых на них операций
SELECT f.field_id, f.cadastral_number, COUNT(ao.operation_id) AS ops_cnt
FROM fields f
LEFT JOIN agro_operations ao ON f.field_id = ao.field_id
GROUP BY f.field_id, f.cadastral_number
ORDER BY ops_cnt DESC, f.field_id;

-- Запрос 40. Загрузка техники: число операций на каждую машину
SELECT m.machine_id, m.model, COUNT(ao.operation_id) AS ops_cnt
FROM machinery m
LEFT JOIN agro_operations ao ON m.machine_id = ao.machine_id
GROUP BY m.machine_id, m.model
ORDER BY ops_cnt DESC, m.machine_id;

-- ---- 3.3. Три соединения трёх таблиц ----

-- Запрос 41. Операции: поле, техника и тип операции
SELECT ao.operation_id, ao.operation_type, f.cadastral_number, m.model
FROM agro_operations ao
INNER JOIN fields f ON ao.field_id = f.field_id
INNER JOIN machinery m ON ao.machine_id = m.machine_id
ORDER BY ao.operation_id;

-- Запрос 42. Операции: исполнитель и его филиал
SELECT ao.operation_type, ao.operation_date, e.full_name, b.branch_name
FROM agro_operations ao
INNER JOIN employees e ON ao.employee_id = e.employee_id
INNER JOIN branches b ON e.branch_id = b.branch_id
ORDER BY b.branch_name, ao.operation_date;

-- Запрос 43. Количество операций и площадь обработанных полей по регионам
SELECT b.region,
       COUNT(ao.operation_id) AS ops_cnt,
       SUM(f.area_hectares) AS area_sum
FROM agro_operations ao
INNER JOIN fields f ON ao.field_id = f.field_id
INNER JOIN branches b ON f.branch_id = b.branch_id
GROUP BY b.region
ORDER BY ops_cnt DESC;

-- =====================================================================
-- 4. Подзапросы (ПР 14, СР 9)
-- =====================================================================

-- ---- 4.1. Три подзапроса в WHERE ----

-- Запрос 44. Поля больше средней площади
SELECT field_id, cadastral_number, area_hectares
FROM fields
WHERE area_hectares > (SELECT AVG(area_hectares) FROM fields);

-- Запрос 45. Животные тяжелее среднего веса
SELECT animal_id, ear_tag, species, weight_kg
FROM animals
WHERE weight_kg > (SELECT AVG(weight_kg) FROM animals);

-- Запрос 46. Самый давно работающий сотрудник
SELECT employee_id, full_name, hire_date
FROM employees
WHERE hire_date = (SELECT MIN(hire_date) FROM employees);

-- ---- 4.2. Три подзапроса с IN ----

-- Запрос 47. Сотрудники, выполнявшие агрооперации
SELECT employee_id, full_name
FROM employees
WHERE employee_id IN (SELECT DISTINCT employee_id FROM agro_operations);

-- Запрос 48. Поля, на которых работали с 2026 года
SELECT field_id, cadastral_number
FROM fields
WHERE field_id IN (SELECT field_id
                   FROM agro_operations
                   WHERE operation_date >= '2026-01-01');

-- Запрос 49. Филиалы, у которых не менее 2 единиц техники
SELECT branch_id, branch_name
FROM branches
WHERE branch_id IN (SELECT branch_id
                    FROM machinery
                    GROUP BY branch_id
                    HAVING COUNT(*) >= 2);

-- ---- 4.3. Три подзапроса в FROM ----

-- Запрос 50. Суммарная площадь полей по филиалам
SELECT b.branch_name, t.total_area
FROM branches b
INNER JOIN (SELECT branch_id, SUM(area_hectares) AS total_area
            FROM fields
            GROUP BY branch_id) t ON b.branch_id = t.branch_id
ORDER BY t.total_area DESC;

-- Запрос 51. Среднее число сотрудников на филиал
SELECT ROUND(AVG(emp_cnt), 2) AS avg_emp_per_branch
FROM (SELECT branch_id, COUNT(*) AS emp_cnt
      FROM employees
      GROUP BY branch_id) t;

-- Запрос 52. Сотрудники, выполнившие более одной операции
SELECT t.employee_id, t.ops_cnt
FROM (SELECT employee_id, COUNT(*) AS ops_cnt
      FROM agro_operations
      GROUP BY employee_id) t
WHERE t.ops_cnt > 1
ORDER BY t.ops_cnt DESC;

-- ---- 4.4. Три коррелированных подзапроса ----

-- Запрос 53. Число сотрудников в каждом филиале
SELECT b.branch_name,
       (SELECT COUNT(*)
        FROM employees e
        WHERE e.branch_id = b.branch_id) AS emp_cnt
FROM branches b;

-- Запрос 54. Поля больше средней площади своего филиала
SELECT f.field_id, f.branch_id, f.area_hectares
FROM fields f
WHERE f.area_hectares > (SELECT AVG(f2.area_hectares)
                         FROM fields f2
                         WHERE f2.branch_id = f.branch_id)
ORDER BY f.branch_id;

-- Запрос 55. Самый давно принятый сотрудник в каждом филиале
SELECT e.branch_id, e.full_name, e.hire_date
FROM employees e
WHERE e.hire_date = (SELECT MIN(e2.hire_date)
                     FROM employees e2
                     WHERE e2.branch_id = e.branch_id)
ORDER BY e.branch_id;
