CREATE TABLE IF NOT EXISTS logs (
    id SERIAL PRIMARY KEY,
    message TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT NOW()
);

INSERT INTO logs (message, created_at) VALUES 
('Старое событие телеметрии', NOW() - INTERVAL '40 days'),
('Актуальное событие GPS', NOW());

CREATE ROLE app_user WITH LOGIN PASSWORD 'app_pass_123';
