# Logistics & Supply Chain Analytics Platform

## Project Overview

The Logistics & Supply Chain Analytics Platform is an end-to-end Snowflake Data Warehouse project designed to manage and analyze logistics operations using AWS S3, Snowflake, Snowpipe, Streams, Tasks, Dynamic Tables, RBAC, Masking Policies, and Power BI dashboards.

The platform supports:

* Shipment tracking
* Warehouse monitoring
* Fuel cost analysis
* Real-time analytics
* Enterprise dashboard reporting

---

# Technologies Used

| Technology     | Purpose                   |
| -------------- | ------------------------- |
| Snowflake      | Cloud Data Warehouse      |
| AWS S3         | Data Storage              |
| Snowpipe       | Auto Ingestion            |
| Streams        | Change Data Capture       |
| Tasks          | Automation                |
| Dynamic Tables | Near Real-time Processing |
| Power BI       | Dashboard Visualization   |
| SQL            | Data Processing           |

---

# Project Architecture

```text
AWS S3
   ↓
Stages
   ↓
RAW Layer
   ↓
Snowpipe
   ↓
Streams
   ↓
TASK (RAW → CORE)
   ↓
CORE Layer
   ↓
Dynamic Tables
   ↓
MART Layer
   ↓
Power BI Dashboard
```

---

# Dataset Files

## CSV Files

* shipment.csv
* vehicle.csv
* driver.csv
* warehouse.csv

## JSON File

* fuelTransaction.json

---

# RAW Layer

## Features Implemented

* CSV File Format
* JSON File Format
* AWS S3 Connection
* Stages
* RAW Tables
* Snowpipe
* Streams

## RAW Tables

* SHIPMENT_RAW
* VEHICLE_RAW
* DRIVER_RAW
* WAREHOUSE_RAW
* FUEL_TRANSACTION_RAW

## Stages

* LOGISTICS_CSV_STAGE
* LOGISTICS_JSON_STAGE

## Pipes

* SHIPMENT_PIPE
* VEHICLE_PIPE
* DRIVER_PIPE
* WAREHOUSE_PIPE
* FUEL_TRANSACTION_PIPE

## Streams

* SHIPMENT_STREAM
* VEHICLE_STREAM
* DRIVER_STREAM
* WAREHOUSE_STREAM
* FUEL_TRANSACTION_STREAM

---

# CORE Layer

## Features Implemented

* Fuel cost validation
* Invalid route rejection
* Vehicle capacity validation
* Duplicate shipment filtering
* Delivery date validation
* Negative fuel cost rejection

## Business Rules

### Delivery date cannot precede dispatch date

```sql
 deliveryDate >= dispatchDate
```

### Vehicle capacity validation

```sql
 loadWeight <= capacity
```

### Duplicate shipment IDs are invalid

```sql
 ROW_NUMBER() filtering
```

### Negative fuel costs are not allowed

```sql
 fuelCost > 0
```

## CORE Tables

* SHIPMENT_CORE
* VEHICLE_CORE
* DRIVER_CORE
* WAREHOUSE_CORE
* FUEL_TRANSACTION_CORE

## TASK

TASK_RAW_TO_CORE automatically moves data from RAW layer to CORE layer every 1 minute.

---

# MART Layer

## Features Implemented

* Dynamic Tables
* Star Schema
* Aggregate Queries
* JOIN Queries
* Materialized Views
* Dashboard Views

## Dimension Tables

* DIM_VEHICLE
* DIM_DRIVER
* DIM_WAREHOUSE
* DIM_DATE

## Fact Tables

* FACT_SHIPMENT
* FACT_FUEL_TRANSACTION

## Views

* LOGISTICS_STAR_SCHEMA_VIEW
* WAREHOUSE_UTILIZATION_VIEW
* FUEL_JSON_VIEW
* DELAYED_SHIPMENT_ALERT_VIEW

## Materialized Views

* FUEL_COST_ANALYSIS_MV

---

# Star Schema

```text
                DIM_VEHICLE
                      |
                      |
DIM_DATE ---- FACT_SHIPMENT ---- DIM_WAREHOUSE
```

---

# Security Features

## RBAC

### Roles

* LOGISTICS_ADMIN_ROLE
* LOGISTICS_ANALYST_ROLE

### Users

* logistics_admin
* logistics_analyst

## Masking Policy

Implemented for:

* contactNumber

Policy Name:

* DRIVER_CONTACT_MASK

---

# Time Travel

Implemented using:

```sql
AT(OFFSET => -60*5)
```

and:

```sql
UNDROP TABLE
```

---

# Zero Copy Cloning

Implemented using:

```sql
CREATE DATABASE LOGISTICS_CLONE_DB
CLONE LOGISTICS_DB;
```

---

# Power BI Dashboard

## Dashboard Features

* KPI Cards
* Map Visual
* Line Chart
* Ribbon Chart
* Slicers
* Hierarchy
* Table Visual

## KPI Cards

* Total Shipments
* Delayed Shipments
* Total Fuel Cost
* Warehouse Count

## Dashboard Visuals

### Map

* City-wise warehouse analysis

### Line Chart

* Fuel cost trend

### Ribbon Chart

* Shipment status trend

### Table

* Delayed shipment details

## Slicers

* city
* shipmentStatus

---

# Dashboard Layout

```text
TOP
--------------------------------
4 KPI Cards
--------------------------------

CENTER
--------------------------------
Map | Line Chart | Ribbon Chart
--------------------------------

BOTTOM
--------------------------------
Delayed Shipment Table
--------------------------------

LEFT SIDE
--------------------------------
2 Slicers
--------------------------------
```

---

# Business Outcomes

* Real-time shipment tracking
* Fuel cost monitoring
* Warehouse utilization analysis
* Delivery delay alerts
* Logistics reporting
* Enterprise analytics

---

# Future Enhancements

* Snowsight dashboards
* Query optimization
* Predictive analytics
* AI-based delay prediction
* Advanced semi-structured analytics
