INSERT INTO agro_operations (operation_id, field_id, crop_id, machine_id, employee_id, operation_type, operation_date) VALUES
(11, 1, 1, 1, 1, 'Осеннее боронование', '2026-10-05'),
(12, 2, 2, 3, 5, 'Внесение минеральных удобрений', '2026-10-12')
ON CONFLICT DO NOTHING;