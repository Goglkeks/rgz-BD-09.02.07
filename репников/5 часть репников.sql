CREATE ROLE analyst NOLOGIN;
CREATE ROLE senior_analysts NOLOGIN;
CREATE ROLE junior_analyst WITH LOGIN PASSWORD 'secure123';

GRANT CONNECT ON DATABASE company_db TO analyst;
GRANT analyst TO junior_analyst;
CREATE SCHEMA reports;

CREATE TABLE reports.sales (
    id SERIAL PRIMARY KEY,
    region VARCHAR(50),
    revenue NUMERIC(10, 2),
    secret_code VARCHAR(20)
);

INSERT INTO reports.sales (region, revenue, secret_code) VALUES
('Новосибирская обл.', 1500.00, 'SEC-001'),
('Алтайский край', 800.00, 'SEC-002'),
('Омская обл.', 2500.00, 'SEC-003');

GRANT USAGE ON SCHEMA reports TO analyst, senior_analysts;
GRANT SELECT, INSERT ON reports.sales TO analyst;
GRANT USAGE, SELECT ON SEQUENCE reports.sales_id_seq TO analyst;
REVOKE SELECT (secret_code) ON reports.sales FROM analyst;

GRANT SELECT, INSERT, UPDATE ON reports.sales TO senior_analysts;

ALTER TABLE reports.sales ENABLE ROW LEVEL SECURITY;

CREATE POLICY revenue_filter ON reports.sales
    FOR SELECT
    USING (revenue > 1000);

CREATE POLICY insert_revenue ON reports.sales
    FOR INSERT
    WITH CHECK (revenue > 500);

CREATE POLICY senior_update ON reports.sales
    FOR UPDATE TO senior_analysts
    USING (true)
    WITH CHECK (revenue > 500);
