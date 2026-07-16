# SkyHeight Airlines - Complete Project Files

This document contains all project files ready to be added to the repository.

## Directory Structure

```
Skyheight_airlines_databricks/
├── README.md (✅ Already committed)
├── transformations/
│   ├── bronze/
│   │   ├── flights.py
│   │   ├── bookings.py
│   │   ├── aircraft.py
│   │   └── airports.py
│   ├── silver/
│   │   ├── flights.py
│   │   ├── bookings.py
│   │   ├── aircraft.py
│   │   └── airports.py
│   └── gold/
│       ├── flight_performance_daily.py
│       ├── revenue_summary.py
│       ├── route_metrics.py
│       └── aircraft_utilization.py
├── notebooks/
│   ├── SkyHeight_Operational_KPIs.py
│   └── SkyHeight_Flight_Delay_Analysis.py
└── dashboard/
    └── dashboard_config.json
```

---

## Next Steps

All transformation files, notebooks, and dashboard configurations are available in your workspace at:
`/Users/riyukhandelwal@gmail.com/skyheight_airlines_data_pipeline_a7c5944f/`

### Option 1: Manual Upload (Recommended)
1. **Go to your GitHub repository**: https://github.com/riyakh/Skyheight_airlines_databricks
2. **Create folders** using GitHub's "Add file" → "Create new file" feature
3. **Upload files** from your local Databricks workspace export

### Option 2: Using Databricks Repos UI
1. **Open the Git folder** in Databricks: `/Repos/riyukhandelwal@gmail.com/Skyheight_airlines_databricks`
2. **Create folders** and **copy files** from your workspace folder
3. **Commit and push** changes through the Repos UI

### Option 3: Local Git Clone
```bash
# Clone the repository
git clone https://github.com/riyakh/Skyheight_airlines_databricks.git
cd Skyheight_airlines_databricks

# Create directory structure
mkdir -p transformations/{bronze,silver,gold} notebooks dashboard

# Copy files from Databricks workspace
# (Download files from workspace and place in respective folders)

# Commit and push
git add .
git commit -m "Add pipeline transformations, notebooks, and dashboard"
git push origin main
```

---

## File Locations in Workspace

### Transformation Files
- **Bronze Layer**: `/Users/riyukhandelwal@gmail.com/skyheight_airlines_data_pipeline_a7c5944f/transformations/bronze/`
- **Silver Layer**: `/Users/riyukhandelwal@gmail.com/skyheight_airlines_data_pipeline_a7c5944f/transformations/silver/`
- **Gold Layer**: `/Users/riyukhandelwal@gmail.com/skyheight_airlines_data_pipeline_a7c5944f/transformations/gold/`

### Notebooks
- **Operational KPIs**: `/Users/riyukhandelwal@gmail.com/skyheight_airlines_data_pipeline_a7c5944f/explorations/SkyHeight Operational KPIs`
- **Flight Delay Analysis**: `/Users/riyukhandelwal@gmail.com/skyheight_airlines_data_pipeline_a7c5944f/explorations/SkyHeight Flight Delay Analysis`

### Dashboard
- **Dashboard File**: `/Users/riyukhandelwal@gmail.com/SkyHeight Airlines Executive Dashboard.lvdash.json`

---

## Quick Reference: File Count

- **Bronze Layer**: 4 files (flights, bookings, aircraft, airports)
- **Silver Layer**: 4 files (flights, bookings, aircraft, airports)  
- **Gold Layer**: 4 files (flight_performance_daily, revenue_summary, route_metrics, aircraft_utilization)
- **Notebooks**: 2 files (27 cells total)
- **Dashboard**: 1 config file (12 widgets, 6 datasets)
- **Total**: 15 files + README

---

## 🎯 Repository Status

✅ **README.md** - Committed and pushed  
⏳ **Transformation files** - Ready in workspace, pending manual upload  
⏳ **Notebooks** - Ready in workspace, pending export  
⏳ **Dashboard** - Config available, pending export

---

## Need Help?

For questions about setting up the repository or exporting files:
1. Check the Databricks documentation on Repos
2. Use the Databricks UI to export notebooks and files
3. Contact: riyukhandelwal@gmail.com

---

**Repository URL**: https://github.com/riyakh/Skyheight_airlines_databricks
