-- Проверка количества записей (должно быть 365 дней и 200 фактов)
SELECT 
    (SELECT COUNT(*) FROM dim_date) AS days_in_2025,
    (SELECT COUNT(*) FROM fact_harvest) AS total_facts;

-- Аналитический запрос 1: Валовой сбор и средняя урожайность (т/га) по культурам
SELECT 
    c.crop_name,
    c.purpose,
    COUNT(fh.harvest_id) AS operations_count,
    SUM(fh.area_hectares) AS total_area_ha,
    SUM(fh.harvest_tons) AS total_harvest_tons,
    ROUND(SUM(fh.harvest_tons) / SUM(fh.area_hectares), 2) AS avg_yield_t_per_ha
FROM fact_harvest fh
JOIN dim_crop c ON fh.crop_key = c.crop_key
GROUP BY c.crop_name, c.purpose
ORDER BY total_harvest_tons DESC;

-- Аналитический запрос 2: Затраты и урожайность по филиалам за 3-й квартал 2025 года
SELECT 
    b.branch_name,
    b.region,
    d.month_name,
    SUM(fh.harvest_tons) AS monthly_tons,
    SUM(fh.expenses) AS monthly_expenses
FROM fact_harvest fh
JOIN dim_branch b ON fh.branch_key = b.branch_key
JOIN dim_date d ON fh.date_key = d.date_key
WHERE d.year = 2025 AND d.quarter = 3
GROUP BY b.branch_name, b.region, d.month, d.month_name
ORDER BY b.branch_name, d.month;