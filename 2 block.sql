EXPLAIN ANALYZE SELECT * FROM employees WHERE branch_id = 1;
EXPLAIN ANALYZE SELECT * FROM fields WHERE soil_type = 'Чернозём тучный';
EXPLAIN ANALYZE SELECT * FROM agro_operations WHERE operation_date >= '2026-05-01';
EXPLAIN ANALYZE SELECT * FROM animals WHERE health_status = 'Здоров';
EXPLAIN ANALYZE SELECT * FROM agro_operations WHERE field_id = 1 AND crop_id = 1;


CREATE INDEX idx_employees_branch_id ON employees(branch_id);
CREATE INDEX idx_fields_soil_type ON fields(soil_type);
CREATE INDEX idx_agro_ops_date ON agro_operations(operation_date);
CREATE INDEX idx_animals_health ON animals(health_status);
CREATE INDEX idx_machinery_branch_id ON machinery(branch_id);
CREATE INDEX idx_agro_ops_field_crop ON agro_operations(field_id, crop_id);


SET enable_seqscan = off;

EXPLAIN ANALYZE SELECT * FROM employees WHERE branch_id = 1;
EXPLAIN ANALYZE SELECT * FROM fields WHERE soil_type = 'Чернозём тучный';
EXPLAIN ANALYZE SELECT * FROM agro_operations WHERE operation_date >= '2026-05-01';
EXPLAIN ANALYZE SELECT * FROM animals WHERE health_status = 'Здоров';
EXPLAIN ANALYZE SELECT * FROM agro_operations WHERE field_id = 1 AND crop_id = 1;

SET enable_seqscan = on;


SELECT indexname, tablename, indexdef FROM pg_indexes WHERE schemaname = 'public' AND indexname LIKE 'idx_%';
SELECT relname AS table_name, indexrelname AS index_name, idx_scan, idx_tup_read FROM pg_stat_user_indexes WHERE indexrelname LIKE 'idx_%';
SELECT indexname, pg_size_pretty(pg_relation_size(indexname::regclass)) AS index_size FROM pg_indexes WHERE schemaname = 'public' AND indexname LIKE 'idx_%';
