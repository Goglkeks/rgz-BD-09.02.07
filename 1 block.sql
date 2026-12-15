CREATE OR REPLACE VIEW v_employees_payroll AS
SELECT 
    e.emp_id, e.full_name, e.position, b.branch_name,
    e.salary AS monthly_salary,
    ROUND(e.salary * 12 * 1.30, 2) AS annual_payroll_with_tax
FROM employees e
JOIN branches b ON e.branch_id = b.branch_id;

CREATE OR REPLACE VIEW v_branch_fields_summary AS
SELECT 
    b.branch_id, b.branch_name, b.region,
    COUNT(f.field_id) AS fields_count,
    COALESCE(SUM(f.area_hectares), 0) AS total_area_ha,
    ROUND(AVG(f.ndvi_index), 2) AS avg_ndvi
FROM branches b
LEFT JOIN fields f ON b.branch_id = f.branch_id
GROUP BY b.branch_id, b.branch_name, b.region;

CREATE VIEW v_machinery_temp AS SELECT machine_id, model, machine_type FROM machinery;
CREATE OR REPLACE VIEW v_machinery_temp AS SELECT machine_id, model, machine_type, engine_hours FROM machinery;
DROP VIEW IF EXISTS v_machinery_temp;

CREATE MATERIALIZED VIEW mv_agro_operations_stats AS
SELECT 
    DATE_TRUNC('month', ao.operation_date)::DATE AS operation_month,
    c.crop_name, ao.operation_type,
    COUNT(ao.operation_id) AS operations_count,
    SUM(f.area_hectares) AS processed_area_ha
FROM agro_operations ao
JOIN crops c ON ao.crop_id = c.crop_id
JOIN fields f ON ao.field_id = f.field_id
GROUP BY 1, c.crop_name, ao.operation_type;

REFRESH MATERIALIZED VIEW mv_agro_operations_stats;

SELECT * FROM v_employees_payroll;
SELECT * FROM v_branch_fields_summary;
SELECT * FROM mv_agro_operations_stats;
