# SkyHeight Airlines - Data Analytics Platform

## 📊 Project Overview

SkyHeight Airlines Data Analytics Platform is a comprehensive end-to-end data pipeline and analytics solution built on Databricks. This project implements a medallion architecture (Bronze → Silver → Gold) to process airline operational data and provide executive-level insights through interactive dashboards and detailed analysis notebooks.

**Total Data Processed:**
- 2,201 flights across 12 airports
- 393,860 bookings generating $210.6M in revenue
- 344,500 unique passengers
- 69 aircraft in active fleet

---

## 🏗️ Architecture

### Medallion Architecture Layers

```
┌─────────────────────────────────────────────────────────────────┐
│                        GOLD LAYER                                │
│  ┌──────────────────────┐  ┌──────────────────────────────┐    │
│  │ gold_flight_         │  │ gold_revenue_summary         │    │
│  │ performance_daily    │  │                              │    │
│  └──────────────────────┘  └──────────────────────────────┘    │
│  ┌──────────────────────┐  ┌──────────────────────────────┐    │
│  │ gold_route_metrics   │  │ gold_aircraft_utilization    │    │
│  └──────────────────────┘  └──────────────────────────────┘    │
└─────────────────────────────────────────────────────────────────┘
                              ▲
                              │
┌─────────────────────────────────────────────────────────────────┐
│                       SILVER LAYER                               │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐       │
│  │ flights  │  │ bookings │  │ aircraft │  │ airports │       │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘       │
└─────────────────────────────────────────────────────────────────┘
                              ▲
                              │
┌─────────────────────────────────────────────────────────────────┐
│                       BRONZE LAYER                               │
│              Raw data ingestion via Auto Loader                  │
│  /Volumes/workspace/skyheight_bronze/source_data/                │
└─────────────────────────────────────────────────────────────────┘
```

---

## 📁 Project Structure

```
Skyheight_airlines_databricks/
├── README.md                           # This file
├── transformations/                     # DLT pipeline transformations
│   ├── bronze/                         # Raw data ingestion
│   │   ├── flights.py                  # Flight operations data
│   │   ├── bookings.py                 # Booking transactions
│   │   ├── aircraft.py                 # Aircraft fleet data
│   │   └── airports.py                 # Airport information
│   ├── silver/                         # Data quality & cleansing
│   │   ├── flights.py                  # Cleaned flight data
│   │   ├── bookings.py                 # Validated bookings
│   │   ├── aircraft.py                 # Clean fleet data
│   │   └── airports.py                 # Validated airports
│   └── gold/                           # Business metrics
│       ├── flight_performance_daily.py # Daily operational KPIs
│       ├── revenue_summary.py          # Revenue analytics
│       ├── route_metrics.py            # Route performance
│       └── aircraft_utilization.py     # Fleet utilization
├── notebooks/                          # Analysis notebooks
│   ├── SkyHeight_Operational_KPIs.py   # Revenue & KPI analysis
│   └── SkyHeight_Flight_Delay_Analysis.py # Delay analysis
├── dashboard/                          # Executive dashboard
│   └── dashboard_config.json           # Dashboard configuration
└── docs/                               # Documentation
    └── PROJECT_DETAILS.md              # Comprehensive project guide
```

---

## 🚀 Quick Start

### Prerequisites
- Databricks Workspace access
- Unity Catalog with workspace catalog
- SQL Warehouse or compute cluster

### Setup Instructions

1. **Clone this repository**
   ```bash
   git clone https://github.com/riyakh/Skyheight_airlines_databricks.git
   cd Skyheight_airlines_databricks
   ```

2. **Create Unity Catalog schemas**
   ```sql
   CREATE SCHEMA IF NOT EXISTS workspace.skyheight_bronze;
   CREATE SCHEMA IF NOT EXISTS workspace.skyheight_silver;
   CREATE SCHEMA IF NOT EXISTS workspace.skyheight_gold;
   ```

3. **Create source data volume**
   ```sql
   CREATE VOLUME IF NOT EXISTS workspace.skyheight_bronze.source_data;
   ```

4. **Upload source CSV files** to `/Volumes/workspace/skyheight_bronze/source_data/`

5. **Create and run DLT pipeline** using the transformation files in `transformations/`

6. **Import notebooks** from `notebooks/` directory

7. **Import dashboard** from `dashboard/dashboard_config.json`

---

## 📊 Key Metrics

### Financial Performance
- **Total Revenue**: $210.64M
- **Average Fare**: $824.97
- **Revenue per Passenger**: $611.42

### Operational Excellence
- **On-Time Performance**: 83.6%
- **Average Delay**: 12.7 minutes
- **Cancellation Rate**: 2.4%

### Fleet Performance
- **Active Aircraft**: 69
- **Load Factor**: 75.6%
- **Total Flights**: 2,201

---

## 🛠️ Technology Stack

- **Platform**: Databricks
- **Pipeline**: Delta Live Tables (DLT)
- **Storage**: Unity Catalog
- **Compute**: Serverless Photon
- **Languages**: SQL, Python, PySpark
- **Visualization**: Lakeview Dashboards

---

## 👥 Contributors

**Riya Khandelwal**  
Email: riyukhandelwal@gmail.com

---

## 📄 License

Internal use only - SkyHeight Airlines proprietary data analytics platform.

---

**Last Updated**: July 16, 2026  
**Version**: 1.0.0  
**Status**: ✅ Production Ready
