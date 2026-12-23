# Microsoft Fabric – End-to-End Data Pipeline

## Overview

Implemented an automated data pipeline in Microsoft Fabric to orchestrate the CFPB Consumer Complaints Analytics workflow.

## Pipeline Execution Flow

1. **Data Ingestion:** Retrieves CFPB complaint data using the Kaggle API and stores the raw data in the Bronze Lakehouse.
2. **Bronze to Silver:** Executes the PySpark notebook to clean, validate and standardize complaint records.
3. **SQL Analytics Endpoint Refresh:** Refreshes the Lakehouse SQL analytics endpoint.
4. **Gold Layer Loading:** Executes the `gold.sp_load_gold` stored procedure to populate the Gold dimension and fact tables.

## Pipeline Monitoring

- Monitored pipeline execution through activity run history.
- Investigated failed activities using error details.
- Validated successful execution of individual pipeline activities.

## DEV-to-PROD Deployment

- Used Microsoft Fabric Deployment Pipelines.
- Deployed components in stages to handle dependencies.
- Validated Production item references.
- Resolved a Gold loading stored procedure source reference issue.
- Verified and reran the Production workflow.

## Outcome

Established an automated workflow connecting data ingestion, transformation and analytical data modelling across Development and Production environments.

## Technologies

Microsoft Fabric | Data Factory | Lakehouse | Warehouse | PySpark | SQL | Stored Procedures
