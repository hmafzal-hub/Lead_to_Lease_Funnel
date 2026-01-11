# Leasing Funnel Analysis (SQL + Excel)

This project analyzes an apartment leasing funnel from lead creation
through tours and leases.\
The goal is to demonstrate core data analytics skills using **SQL for
data modeling and analysis** and **Excel for dashboarding**.

The project focuses on realistic, imperfect data and emphasizes clean
fundamentals over complex infrastructure.

------------------------------------------------------------------------

## Problem Statement

Property managers want to understand: - How many leads convert into
tours and leases - How performance changes over time - Which lead
sources drive the most volume - Overall funnel conversion rates

This project builds a simple, end-to-end analytics workflow to answer
those questions.

------------------------------------------------------------------------

## Dataset Overview

The project uses four datasets:

-   **Leads** -- lead information (source, budget, status, created date)
-   **Tours** -- scheduled and attended property tours
-   **Leases** -- signed leases with rent and term details
-   **Properties** -- property reference data

The raw data intentionally contains missing values and inconsistencies
to reflect real-world scenarios.

------------------------------------------------------------------------

## Data Cleaning & Modeling

Data cleaning is handled without modifying raw CSVs, using repeatable
SQL logic.

Key steps: - Standardizing lead sources and statuses - Casting dates and
numeric fields - Handling missing values explicitly - Enforcing
referential integrity - Resolving orphan records - Creating clean
analysis-ready views

------------------------------------------------------------------------

## Database

-   PostgreSQL
-   Tables: leads, tours, leases, properties
-   Analytics performed using clean SQL views

------------------------------------------------------------------------

## Dashboard

### KPIs

-   Total Leads
-   Toured Leads
-   Leased Leads
-   Lead → Tour Conversion
-   Lead → Lease Conversion
-   Average Monthly Budget

### Visuals

-   Leads, Tours, and Leases by Month
-   Lead Volume by Source
-   Interactive Month Filter

------------------------------------------------------------------------

## Example SQL Queries

### Monthly Lead Volume

``` sql
select
  date_trunc('month', created_at)::date as month,
  count(*) as leads
from leads
where created_at is not null
group by 1
order by 1;
```

### Lead to Lease Funnel by Property

``` sql
select
  p.property_name,
  count(distinct l.lead_id) as leads,
  count(distinct l.lead_id) filter (where t.tour_date is not null) as toured,
  count(distinct l.lead_id) filter (where x.lease_date is not null) as leased,
  round(
    (count(distinct l.lead_id) filter (where x.lease_date is not null))::numeric
    / count(distinct l.lead_id),
    3
  ) as lead_to_lease_rate
from leads l
join properties p on p.property_id = l.property_id
left join tours t on t.lead_id = l.lead_id
left join leases x on x.lead_id = l.lead_id
group by p.property_name
order by lead_to_lease_rate desc;
```

------------------------------------------------------------------------

## Assumptions & Limitations

-   KPIs exclude records with missing critical fields
-   Some records were filtered or remapped to preserve referential
    integrity
-   Dataset size is for demonstration purposes only

------------------------------------------------------------------------

## Tools Used

-   PostgreSQL
-   SQL
-   Python (Polars)
-   Power BI

------------------------------------------------------------------------

## Dashboard Preview

![alt text](image.png)
