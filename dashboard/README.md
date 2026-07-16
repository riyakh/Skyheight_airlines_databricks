# SkyHeight Airlines Executive Dashboard

## Overview

This folder contains the configuration for the **SkyHeight Airlines Executive Dashboard**, a comprehensive Lakeview dashboard with 12 interactive widgets displaying key operational and financial metrics.

## Dashboard Components

### KPI Counters (8 widgets)
1. **Total Revenue**: $210.6M
2. **Total Bookings**: 393,860
3. **Total Flights**: 2,201
4. **On-Time Rate**: 83.6%
5. **Average Load Factor**: 75.6%
6. **Total Passengers**: 344,500
7. **Average Delay**: 12.7 minutes
8. **Cancellation Rate**: 2.4%

### Visualizations (4 widgets)
1. **Revenue by Booking Class** - Bar Chart
   - Business: $94.5M (44.9%)
   - Economy: $93.2M (44.3%)
   - Premium Economy: $22.9M (10.8%)

2. **Revenue Trends Over Time** - Line Chart
   - Daily revenue trends
   - Temporal patterns analysis

3. **Top Routes by Revenue** - Table
   - Route rankings with metrics
   - Load factor and delay data

4. **Flight Delays by Cause** - Table
   - Weather delays: 85 incidents
   - Crew delays: 89 incidents
   - Technical delays: 0
   - Air traffic delays: 0

## Data Sources

All dashboard datasets query the gold layer tables:
- `workspace.skyheight_gold.gold_revenue_summary`
- `workspace.skyheight_gold.gold_flight_performance_daily`
- `workspace.skyheight_gold.gold_route_metrics`

## Files

- **dashboard_config.json** - Complete dashboard configuration
  - 6 datasets with SQL queries
  - 12 widget specifications
  - Metric aggregations and formatting

## How to Import

### Option 1: Databricks UI
1. Go to **Dashboards** in Databricks
2. Click **Create Dashboard**
3. Import using the queries and widget configs from `dashboard_config.json`

### Option 2: From Existing Dashboard
The dashboard already exists in the workspace at:
```
/Users/riyukhandelwal@gmail.com/SkyHeight Airlines Executive Dashboard.lvdash.json
```

### Option 3: Recreate Manually
Use the configuration file as a reference to:
1. Create each dataset with the provided SQL queries
2. Add widgets with the specified types and configurations
3. Arrange widgets on the canvas

## Prerequisites

- Databricks workspace access
- SQL Warehouse or compute cluster
- Read permissions on gold layer tables
- Lakeview dashboard access

## Usage

Once imported, the dashboard:
- ✅ Auto-refreshes from gold tables
- ✅ Provides interactive filtering
- ✅ Displays real-time metrics
- ✅ Enables data-driven decision making

## Customization

Modify `dashboard_config.json` to:
- Add new widgets
- Update SQL queries
- Change visualization types
- Adjust layouts and filters

---

**Dashboard Location**: `/Users/riyukhandelwal@gmail.com/SkyHeight Airlines Executive Dashboard.lvdash.json`  
**Last Updated**: July 16, 2026  
**Status**: ✅ Production Ready
