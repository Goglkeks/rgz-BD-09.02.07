CREATE TABLE dim_branch (
    branch_key SERIAL PRIMARY KEY,
    branch_id INT UNIQUE NOT NULL,
    branch_name VARCHAR(100) NOT NULL,
    region VARCHAR(100) NOT NULL,
    head_director VARCHAR(150) NOT NULL
);

CREATE TABLE dim_crop (
    crop_key SERIAL PRIMARY KEY,
    crop_id INT UNIQUE NOT NULL,
    crop_name VARCHAR(100) NOT NULL,
    variety VARCHAR(100) NOT NULL,
    purpose VARCHAR(50) NOT NULL
);

CREATE TABLE dim_date (
    date_key INT PRIMARY KEY,
    full_date DATE UNIQUE NOT NULL,
    year INT NOT NULL,
    quarter INT NOT NULL,
    month INT NOT NULL,
    day_name VARCHAR(20) NOT NULL,
    month_name VARCHAR(20) NOT NULL
);

CREATE TABLE fact_harvest (
    harvest_id SERIAL PRIMARY KEY,
    branch_key INT NOT NULL REFERENCES dim_branch(branch_key),
    crop_key INT NOT NULL REFERENCES dim_crop(crop_key),
    date_key INT NOT NULL REFERENCES dim_date(date_key),
    area_hectares NUMERIC(10, 2) NOT NULL CHECK (area_hectares > 0),
    harvest_tons NUMERIC(12, 2) NOT NULL CHECK (harvest_tons >= 0),
    expenses NUMERIC(12, 2) NOT NULL CHECK (expenses > 0)
);
