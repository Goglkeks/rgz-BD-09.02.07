INSERT INTO machinery (branch_id, model, machine_type, gps_tracker_id)
VALUES (1, 'Тестовый трактор', 'Трактор', 'GPS-JD-001');

INSERT INTO fields (branch_id, cadastral_number, area_hectares, soil_type)
VALUES (1, '23:43:0102001:999', -15.00, 'Чернозём');

INSERT INTO branches (branch_name, region, head_director, budget)
VALUES (NULL, 'Томская область', 'Тестов И.И.', 1000000);

INSERT INTO fields (branch_id, cadastral_number, area_hectares, soil_type)
VALUES (999, '23:43:0102001:888', 50.00, 'Чернозём');

INSERT INTO machine_schedules (machine_id, field_id, work_period)
VALUES (1, 2, '[2026-05-01 12:00, 2026-05-01 15:00)');