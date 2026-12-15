ALTER TABLE fields ADD COLUMN ndvi_index NUMERIC(3, 2) CHECK (ndvi_index BETWEEN 0 AND 1);
ALTER TABLE machinery ADD COLUMN engine_hours INT DEFAULT 0 CHECK (engine_hours >= 0);
ALTER TABLE animals ADD COLUMN daily_milk_yield_l NUMERIC(5, 2) DEFAULT 0;

UPDATE fields SET ndvi_index = 0.78 WHERE field_id IN (1, 2, 3);
UPDATE machinery SET engine_hours = 1450 WHERE machine_id IN (1, 3, 5);
UPDATE animals SET daily_milk_yield_l = 32.5 WHERE animal_id IN (1, 2, 7);

UPDATE employees SET salary = salary * 1.10 WHERE emp_id IN (1, 2, 5);
UPDATE fields SET soil_type = 'Чернозём тучный' WHERE field_id IN (1, 4, 5);
UPDATE animals SET health_status = 'Здоров', weight_kg = 112.00 WHERE animal_id = 3;
UPDATE animals SET weight_kg = 625.00 WHERE animal_id = 1;
UPDATE animals SET weight_kg = 492.00 WHERE animal_id = 8;

DELETE FROM machine_schedules WHERE schedule_id = 10;
DELETE FROM machine_schedules WHERE lower(work_period) >= '2026-05-08 00:00:00';