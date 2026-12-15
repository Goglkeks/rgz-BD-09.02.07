CREATE TABLE branches (
    branch_id SERIAL PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL UNIQUE,
    region VARCHAR(80) NOT NULL,
    head_director VARCHAR(100) NOT NULL,
    budget NUMERIC(14, 2) NOT NULL CHECK (budget > 0)
);

CREATE TABLE employees (
    emp_id SERIAL PRIMARY KEY,
    branch_id INT NOT NULL REFERENCES branches(branch_id) ON DELETE RESTRICT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    position VARCHAR(80) NOT NULL,
    salary NUMERIC(10, 2) NOT NULL CHECK (salary >= 20000),
    hire_date DATE NOT NULL
);

CREATE TABLE crops (
    crop_id SERIAL PRIMARY KEY,
    crop_name VARCHAR(80) NOT NULL UNIQUE,
    variety VARCHAR(80) NOT NULL,
    purpose VARCHAR(40) NOT NULL CHECK (purpose IN ('Товарная', 'Кормовая', 'Семенная'))
);

CREATE TABLE fields (
    field_id SERIAL PRIMARY KEY,
    branch_id INT NOT NULL REFERENCES branches(branch_id),
    cadastral_number VARCHAR(30) NOT NULL UNIQUE,
    area_hectares NUMERIC(8, 2) NOT NULL CHECK (area_hectares > 0),
    soil_type VARCHAR(60) NOT NULL
);

CREATE TABLE machinery (
    machine_id SERIAL PRIMARY KEY,
    branch_id INT NOT NULL REFERENCES branches(branch_id),
    model VARCHAR(80) NOT NULL,
    machine_type VARCHAR(60) NOT NULL,
    gps_tracker_id VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE agro_operations (
    operation_id SERIAL PRIMARY KEY,
    field_id INT NOT NULL REFERENCES fields(field_id),
    crop_id INT NOT NULL REFERENCES crops(crop_id),
    machine_id INT NOT NULL REFERENCES machinery(machine_id),
    emp_id INT NOT NULL REFERENCES employees(emp_id),
    operation_type VARCHAR(100) NOT NULL,
    operation_date DATE NOT NULL
);

CREATE TABLE livestock_complexes (
    complex_id SERIAL PRIMARY KEY,
    branch_id INT NOT NULL REFERENCES branches(branch_id),
    complex_name VARCHAR(100) NOT NULL UNIQUE,
    specialization VARCHAR(60) NOT NULL,
    max_capacity INT NOT NULL CHECK (max_capacity > 0)
);

CREATE TABLE farms (
    farm_id SERIAL PRIMARY KEY,
    complex_id INT NOT NULL REFERENCES livestock_complexes(complex_id),
    manager_id INT NOT NULL REFERENCES employees(emp_id),
    farm_name VARCHAR(100) NOT NULL,
    housing_type VARCHAR(60) NOT NULL
);

CREATE TABLE animals (
    animal_id SERIAL PRIMARY KEY,
    farm_id INT NOT NULL REFERENCES farms(farm_id),
    ear_tag VARCHAR(30) NOT NULL UNIQUE,
    species VARCHAR(50) NOT NULL,
    breed VARCHAR(60) NOT NULL,
    birth_date DATE NOT NULL,
    weight_kg NUMERIC(6, 2) NOT NULL CHECK (weight_kg > 0),
    health_status VARCHAR(40) NOT NULL DEFAULT 'Здоров'
);

CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE TABLE machine_schedules (
    schedule_id SERIAL PRIMARY KEY,
    machine_id INT NOT NULL REFERENCES machinery(machine_id),
    field_id INT NOT NULL REFERENCES fields(field_id),
    work_period TSRANGE NOT NULL,
    CONSTRAINT excl_machine_time EXCLUDE USING gist (machine_id WITH =, work_period WITH &&)
);