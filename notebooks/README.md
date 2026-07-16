# SkyHeight Airlines - Analysis Notebooks

This folder contains the analysis notebooks for the SkyHeight Airlines Data Analytics Platform.

## Notebooks Overview

### 1. SkyHeight Operational KPIs
**File**: Available in Databricks workspace  
**Location**: `/Users/riyukhandelwal@gmail.com/skyheight_airlines_data_pipeline_a7c5944f/explorations/SkyHeight Operational KPIs`  
**Cells**: 27

**Analysis Sections:**
1. **Flight Delay Analysis** - Comprehensive delay metrics with visualizations
2. **Total Revenue Summary** - KPI metrics ($210.64M total revenue)
3. **Revenue by Booking Class** - Business ($94.5M), Economy ($93.2M), Premium Economy ($22.9M)
4. **Revenue by Route Analysis** - Top 10 routes by profitability
5. **Revenue Trends Over Time** - Daily trends with 7-day moving average
6. **Average Fare Analysis** - Fare distribution by class and route
7. **Passenger Booking Patterns** - Load factors and booking preferences
8. **Executive KPI Dashboard** - Comprehensive visualization dashboard

**Key Insights:**
- Total Revenue: $210.64M from 393,860 bookings
- 344,500 unique passengers across 2,201 flights
- 83.6% on-time arrival rate
- 75.6% average load factor
- Top route: DFW-ORD with $6.6M revenue

**Technologies:**
- PySpark for data processing
- Pandas for analysis
- Matplotlib & Seaborn for visualizations
- SQL queries against gold layer tables

---

### 2. SkyHeight Flight Delay Analysis  
**File**: Available in Databricks workspace  
**Location**: `/Users/riyukhandelwal@gmail.com/skyheight_airlines_data_pipeline_a7c5944f/explorations/SkyHeight Flight Delay Analysis`  
**Cells**: 1 (comprehensive analysis)

**Analysis Sections:**
1. **KPI Summary Dashboard** - 6 key operational metrics with gauges
2. **Flight Operations Metrics** - Daily trends and delay causes
3. **Route Performance Analysis** - Efficiency by route
4. **Fleet Performance** - Analysis by aircraft type
5. **Operational Recommendations** - Data-driven action items

**Delay Breakdown:**
- Crew Delays: 89 incidents (51.1%) - Primary improvement area
- Weather Delays: 85 incidents (48.9%)
- Technical Delays: 0 incidents
- Air Traffic Delays: 0 incidents

**Key Metrics:**
- On-Time Performance: 83.6% (exceeds 80% target)
- Average Delay: 12.7 minutes
- Cancellation Rate: 2.4%
- Fleet Load Factor: 75.6%

---

## How to Import

### Option 1: Direct Link (Databricks Workspace)
Navigate to the notebook locations above in your Databricks workspace.

### Option 2: Export from Workspace
1. Open the notebook in Databricks
2. Click File → Export → Source file (.py)
3. Save to this directory

### Option 3: Clone from Workspace
Use Databricks CLI or Repos to sync notebooks:
```bash
databricks workspace export-dir \
  "/Users/riyukhandelwal@gmail.com/skyheight_airlines_data_pipeline_a7c5944f/explorations" \
  "./notebooks" --profile YOUR_PROFILE
```

---

## Running the Notebooks

### Prerequisites
- Databricks workspace access
- Compute cluster or SQL warehouse attached
- Read permissions on gold layer tables:
  - `workspace.skyheight_gold.gold_flight_performance_daily`
  - `workspace.skyheight_gold.gold_revenue_summary`
  - `workspace.skyheight_gold.gold_route_metrics`
  - `workspace.skyheight_gold.gold_aircraft_utilization`

### Execution
1. Import notebook to Databricks workspace
2. Attach compute (SQL Warehouse or cluster with Python support)
3. Run All cells or execute individually

---

## Dependencies

**Python Libraries:**
- `pandas` - Data manipulation
- `matplotlib` - Visualization
- `seaborn` - Statistical visualizations
- `numpy` - Numerical operations

**Databricks:**
- PySpark (pre-installed)
- Unity Catalog access
- Delta Lake tables

---

## Output

Each notebook generates:
- ✅ Formatted console output with metrics
- ✅ Multiple visualization charts
- ✅ Summary statistics and insights
- ✅ Actionable recommendations

---

**Last Updated**: July 16, 2026  
**Status**: ✅ Production Ready
