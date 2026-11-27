# MonCity Data Warehouse

An Oracle-based dimensional data warehouse designed to support analytics for a smart-city autonomous transport system. The project integrates booking, vehicle maintenance, and accident data, with data-quality remediation, dimensional modelling, validation, and Power BI analysis.

## Project Overview

MonCity operates a fleet of autonomous vehicles across four zones. Its operational database records passenger bookings, vehicle maintenance activities, maintenance teams, research centres, and accident information.

This project transforms that operational data into a dimensional warehouse designed for management reporting and analytical queries.

The workflow covers:

- Operational database exploration
- Data profiling and quality assessment
- Data cleaning and validation
- Dimensional modelling
- Aggregated and transaction-level warehouse designs
- Oracle SQL implementation
- Fact-table validation
- Business-question analysis
- Power BI visualisation

## Technologies

- Oracle Database
- SQL
- Dimensional Modelling
- Star Schema Design
- Bridge Tables
- Data Cleaning
- Power BI
- Draw.io

## Operational Database

The source database contains entities for passengers, faculties, bookings, vehicles, maintenance activities, maintenance teams, research centres, accidents, and error information.

![Operational Database ERD](images/operational_erd.png)

## Data Quality

The operational database was profiled before warehouse construction. Several data-quality problems were identified and handled using separate cleaned working tables so that the original source tables remained unchanged.

Key issues included:

- Invalid passenger-to-faculty reference
- Duplicate booking record
- Negative maintenance cost
- Missing accident identifier
- Inconsistent error descriptions
- Invalid accident-to-error reference

Examples include mapping unsupported categorical values to controlled `Unknown` members, removing an exact duplicate booking, correcting an anomalous negative maintenance cost, and preserving incomplete accident records rather than deleting valid information.

## Version 1 — Aggregated Data Warehouse

Version 1 stores measures at the highest aggregation level required for the analytical questions.

![Version 1 Star Schema](images/v1_star_schema.png)

### Booking Fact

**Grain**

`Month × Faculty × Passenger Age Group × Car Body Type`

**Measure**

- Number of bookings

The booking warehouse uses:

- `A2_TIMEDIM`
- `A2_FACULTYDIM`
- `A2_AGEGROUPDIM`
- `A2_CARBODYTYPEDIM`
- `A2_BOOKINGFACT`

The populated booking fact contains **2,853 aggregated rows representing 10,000 cleaned booking records**.

### Maintenance Fact

**Grain**

`Maintenance Type × Car Body Type × Maintenance Team Group`

**Measures**

- Number of maintenance records
- Total maintenance cost

The maintenance warehouse uses a bridge structure because maintenance teams may belong to multiple research centres.

`A2_TEAMGROUPDIM` stores each unique research-centre combination, while `A2_TEAMCENTERBRIDGE` resolves the many-to-many relationship.

This prevents maintenance measures from being duplicated during aggregation.

The populated maintenance fact contains:

- **60 aggregated rows**
- **1,001 maintenance records**
- **$302,900 total maintenance cost**

### Accident Fact

**Grain**

`Car × Accident Zone × Error Code × Damage Severity`

**Measure**

- Number of accident participations

The accident fact contains:

- **552 aggregated rows**
- **1,002 car-accident participations**

The value represents vehicle participation in accidents rather than unique accident events because a single accident may involve multiple vehicles.

## Version 2 — Transaction-Level Warehouse

Version 2 retains records at Level 0 with no aggregation.

![Version 2 Star Schema](images/v2_star_schema.png)

This model preserves individual:

- Booking transactions
- Maintenance transactions
- Car-accident participations

The transaction-level design provides greater drill-down capability, while Version 1 is optimised for management-level analytical queries.

## Validation

The warehouse was validated against the cleaned operational data.

| Fact Area | Aggregated Rows | Represented Records |
|---|---:|---:|
| Booking | 2,853 | 10,000 |
| Maintenance | 60 | 1,001 |
| Accident | 552 | 1,002 participations |

Maintenance expenditure was independently validated at **$302,900**.

Business-query results from the dimensional warehouse were also cross-checked against the cleaned operational tables.

## Power BI Dashboard

The final dimensional warehouse was connected to Power BI for descriptive analysis of passenger demand, maintenance expenditure, vehicle costs, and accident patterns.

![Power BI Dashboard](images/powerbi_dashboard.png)

## Example Analytical Results

### Passenger Demand

Of 10,000 bookings:

- Middle-aged adults: **5,062 — 50.6%**
- Young adults: **4,085 — 40.9%**
- Older adults: **853 — 8.5%**

Approximately **91.5% of bookings were made by passengers aged 18–59**.

### Maintenance Expenditure

Total maintenance expenditure was **$302,900**.

By maintenance type:

- Regular maintenance — **$115,000**
- Battery replacement — **$68,800**
- Lidar system upgrades — **$59,100**
- Sensor upgrades — **$39,600**
- System upgrades — **$20,400**

By vehicle type:

- Bus — **$113,500**
- People Mover — **$100,600**
- Mini Bus — **$88,800**

### Accident Analysis

The warehouse contains **1,002 car-accident participations**.

By zone:

- ZoneC — **262**
- ZoneB — **248**
- ZoneD — **248**
- ZoneA — **244**

Severe-damage incidents accounted for **178 accident participations**.

## Example Business Queries

The warehouse supports analytical questions such as:

- How many bookings were made by IT faculty passengers in July using buses?
- How many bookings were made by each passenger age group?
- How many maintenance records involved teams associated with research centre CE04?
- What was the total maintenance cost by maintenance type for mini buses?
- How many accident participations occurred for specific cars and zones?
- Which error codes were associated with accidents for individual vehicles?
- How many severe-damage accident participations were associated with a specific car?

## Management Insight

The analysis indicates that passenger demand is concentrated among young and middle-aged users, while buses account for the highest overall maintenance expenditure.

A network-wide preventive maintenance and safety-monitoring strategy would therefore be appropriate, with additional attention given to bus maintenance costs and severe-damage incidents.

Passenger demand patterns can also support fleet-allocation and capacity-planning decisions.

## Repository Structure

```text
moncity-data-warehouse/
│
├── sql/
│   ├── 01_data_exploration_and_cleaning.sql
│   ├── 02_v1_warehouse_implementation.sql
│   └── 03_validation_and_business_queries.sql
│
├── images/
│   ├── operational_erd.png
│   ├── v1_star_schema.png
│   ├── v2_star_schema.png
│   └── powerbi_dashboard.png
│
└── README.md
```

## Running the SQL

The scripts are written for Oracle Database and assume access to the source `MonCity` schema.

Run them in this order:

```text
1. 01_data_exploration_and_cleaning.sql
2. 02_v1_warehouse_implementation.sql
3. 03_validation_and_business_queries.sql
```

### 1. Data Exploration and Cleaning

Profiles the operational database, identifies data-quality issues, creates cleaned working tables, and validates the corrections.

### 2. Version-1 Warehouse Implementation

Creates and populates the aggregated fact tables, dimensions, bridge structures, primary keys, and foreign keys.

### 3. Validation and Business Queries

Validates warehouse totals and executes analytical queries against the dimensional model.

## Key Data-Engineering Concepts Demonstrated

- Operational database profiling
- Data-quality remediation
- Referential-integrity validation
- Dimensional modelling
- Fact-table grain definition
- Aggregated warehouse design
- Transaction-level warehouse design
- Many-to-many bridge modelling
- Controlled unknown members
- Primary and foreign key enforcement
- Cross-validation between source and warehouse data
- Business intelligence reporting

## Data Availability

The original MonCity operational dataset is not included in this repository.

The repository contains the SQL implementation, dimensional designs, visualisations, and documentation required to demonstrate the data-engineering workflow without redistributing the original source database.

## Author

**Arham Chowdary**

Master of Data Science  
Data Warehousing · SQL · Database Design · Analytics
