CREATE OR REPLACE FUNCTION fn_calc_agro_norm(p_area_ha NUMERIC, p_norm_per_ha NUMERIC DEFAULT 150.00) 
RETURNS NUMERIC AS $$
BEGIN
    RETURN ROUND(p_area_ha * p_norm_per_ha, 2);
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION fn_evaluate_ndvi(p_field_id INT) 
RETURNS VARCHAR AS $$
DECLARE
    v_ndvi NUMERIC(3, 2);
BEGIN
    SELECT ndvi_index INTO v_ndvi FROM fields WHERE field_id = p_field_id;
    IF v_ndvi IS NULL THEN RETURN 'Данные NDVI отсутствуют';
    ELSIF v_ndvi >= 0.70 THEN RETURN 'Отличная вегетация';
    ELSIF v_ndvi >= 0.40 THEN RETURN 'Умеренная вегетация';
    ELSE RETURN 'Низкая вегетация';
    END IF;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION fn_increase_salary(p_emp_id INT, p_percent NUMERIC) 
RETURNS TEXT AS $$
DECLARE
    v_new_salary NUMERIC;
BEGIN
    IF p_percent <= 0 OR p_percent > 100 THEN
        RAISE EXCEPTION 'Некорректный процент: %', p_percent;
    END IF;
    UPDATE employees SET salary = ROUND(salary * (1 + p_percent / 100.0), 2)
    WHERE emp_id = p_emp_id RETURNING salary INTO v_new_salary;
    IF NOT FOUND THEN RAISE EXCEPTION 'Сотрудник с ID % не найден', p_emp_id; END IF;
    RETURN 'Новая зарплата: ' || v_new_salary;
EXCEPTION WHEN OTHERS THEN
    RETURN 'Ошибка: ' || SQLERRM;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION fn_get_branch_operations(p_branch_id INT)
RETURNS TABLE (op_date DATE, cadastral VARCHAR, crop VARCHAR, operation VARCHAR, machine_model VARCHAR, agronomist VARCHAR) AS $$
BEGIN
    RETURN QUERY
    SELECT ao.operation_date, f.cadastral_number, c.crop_name, ao.operation_type, m.model, e.full_name
    FROM agro_operations ao
    JOIN fields f ON ao.field_id = f.field_id
    JOIN crops c ON ao.crop_id = c.crop_id
    JOIN machinery m ON ao.machine_id = m.machine_id
    JOIN employees e ON ao.emp_id = e.emp_id
    WHERE f.branch_id = p_branch_id
    ORDER BY ao.operation_date DESC;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION fn_count_animals(p_farm_id INT) RETURNS INT AS $$
DECLARE v_cnt INT;
BEGIN
    SELECT COUNT(*) INTO v_cnt FROM animals WHERE farm_id = p_farm_id;
    RETURN v_cnt;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION fn_count_animals(p_species VARCHAR, p_health VARCHAR DEFAULT 'Здоров') RETURNS INT AS $$
DECLARE v_cnt INT;
BEGIN
    SELECT COUNT(*) INTO v_cnt FROM animals WHERE species ILIKE '%' || p_species || '%' AND health_status = p_health;
    RETURN v_cnt;
END;
$$ LANGUAGE plpgsql;


SELECT fn_calc_agro_norm(145.50);
SELECT fn_evaluate_ndvi(1);
SELECT fn_increase_salary(1, 5);
SELECT fn_increase_salary(999, 10);
SELECT * FROM fn_get_branch_operations(1);
SELECT fn_count_animals(1);
SELECT fn_count_animals('КРС');


