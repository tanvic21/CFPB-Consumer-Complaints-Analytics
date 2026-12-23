# Project Architecture

## CFPB Consumer Complaints Analytics – Microsoft Fabric

The project follows a Medallion Architecture to process consumer complaint data from ingestion to business reporting.

### Workflow

**1. Data Ingestion**
- Kaggle API
- Microsoft Fabric Data Factory

**2. Bronze Layer**
- Raw complaint data
- Fabric Lakehouse

**3. Silver Layer**
- PySpark transformations
- Data profiling
- Data validation
- Data cleaning
- Quarantine handling

**4. Gold Layer**
- Fabric Warehouse
- Seven dimension tables
- One fact table
- SQL stored procedure

**5. Analytics**
- Semantic Model
- DAX Measures
- Three-page Power BI Report

**6. Deployment**
- Development environment
- Fabric Deployment Pipeline
- Production environment

### Data Reconciliation

903,983 source records = 896,931 Silver records + 7,052 quarantined records.
