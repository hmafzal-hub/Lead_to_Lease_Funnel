-- Excel + SQL Fundamentals Project: Apartment Leasing Funnel
-- Works in SQLite / Postgres with minor syntax tweaks.

-- 1) Tables (types are SQLite-friendly)
DROP TABLE IF EXISTS properties;
DROP TABLE IF EXISTS leads;
DROP TABLE IF EXISTS tours;
DROP TABLE IF EXISTS leases;

CREATE TABLE properties (
  property_id INTEGER PRIMARY KEY,
  property_name TEXT,
  city TEXT,
  units INTEGER
);

CREATE TABLE leads (
  lead_id INTEGER PRIMARY KEY,
  property_id INTEGER,
  lead_name TEXT,
  email TEXT,
  phone TEXT,
  created_at DATE,
  desired_move_in DATE,
  bedrooms INTEGER,
  monthly_budget REAL,
  lead_source TEXT,
  lead_status TEXT,
  lead_assigned_month INTEGER,
  has_budget BOOL,
  has_property BOOL,
  FOREIGN KEY(property_id) REFERENCES properties(property_id)
);

create table tours (
  tour_id bigint generated always as identity primary key,
  lead_id int not null,
  tour_date date,
  tour_type text,
  attended boolean,
  constraint tours_lead_id_fkey
    foreign key (lead_id) references leads(lead_id)
);

create table leases (
  lease_id bigint generated always as identity primary key,
  lead_id int not null,
  lease_date date,
  monthly_rent numeric(10,2),
  lease_term_months int,
  constraint leases_lead_id_fkey
    foreign key (lead_id) references leads(lead_id)
);


-- 2) Load data
-- SQLite CLI example:
-- .mode csv
-- .import properties_clean.csv properties
-- .import leads_clean.csv leads
-- .import tours_clean.csv tours
-- .import leases_clean.csv leases

-- 3) Starter queries

-- A) Leads by property and source (aggregate)
SELECT
  p.property_name,
  l.lead_source,
  COUNT(*) AS leads
FROM leads l
JOIN properties p ON p.property_id = l.property_id
GROUP BY 1,2
ORDER BY leads DESC;

-- B) Monthly leads trend (time series)
SELECT
  strftime('%Y-%m', created_at) AS month,
  COUNT(*) AS leads
FROM leads
WHERE created_at IS NOT NULL
GROUP BY 1
ORDER BY 1;

-- C) Funnel counts + conversion (join + conditional aggregates)
WITH base AS (
  SELECT
    l.lead_id,
    l.property_id,
    l.created_at,
    MAX(CASE WHEN t.tour_date IS NOT NULL THEN 1 ELSE 0 END) AS had_tour,
    MAX(CASE WHEN t.attended = 1 THEN 1 ELSE 0 END) AS attended_tour,
    MAX(CASE WHEN x.lease_date IS NOT NULL THEN 1 ELSE 0 END) AS leased
  FROM leads l
  LEFT JOIN tours t  ON t.lead_id = l.lead_id
  LEFT JOIN leases x ON x.lead_id = l.lead_id
  GROUP BY 1,2,3
)
SELECT
  p.property_name,
  COUNT(*) AS leads,
  SUM(had_tour) AS toured,
  SUM(attended_tour) AS attended,
  SUM(leased) AS leases,
  ROUND(1.0*SUM(had_tour)/COUNT(*), 3) AS lead_to_tour_rate,
  ROUND(1.0*SUM(leased)/COUNT(*), 3) AS lead_to_lease_rate
FROM base b
JOIN properties p ON p.property_id = b.property_id
GROUP BY 1
ORDER BY lead_to_lease_rate DESC;

-- D) Avg rent by bedroom count (simple analytic)
SELECT
  l.bedrooms,
  AVG(x.monthly_rent) AS avg_rent,
  COUNT(*) AS leases
FROM leases x
JOIN leads l ON l.lead_id = x.lead_id
WHERE l.bedrooms IS NOT NULL AND x.monthly_rent IS NOT NULL
GROUP BY 1
ORDER BY 1;