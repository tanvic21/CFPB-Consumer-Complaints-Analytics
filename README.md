# CFPB Consumer Complaints Analytics | Microsoft Fabric

## Project Overview

An end-to-end data engineering and analytics project built using Microsoft Fabric to process and analyze real-world consumer financial complaint data from the Consumer Financial Protection Bureau (CFPB).

The project demonstrates a complete data pipeline using Medallion Architecture, covering data ingestion, data cleaning, dimensional modelling, pipeline automation, Power BI reporting, and Development-to-Production deployment.

## Project Architecture

The solution follows the Medallion Architecture:

- **Bronze Layer:** Ingests and preserves raw complaint data in Microsoft Fabric Lakehouse.
- **Silver Layer:** Uses PySpark for data profiling, validation, cleaning, standardization, and quarantine handling.
- **Gold Layer:** Uses Fabric Warehouse and SQL to build a dimensional model for analytical reporting.

## Dataset Overview

- **Data Source:** CFPB Consumer Complaint Database
- **Initial Records:** 903,983
- **Silver Records:** 896,931
- **Quarantined Records:** 7,052

Data reconciliation:

896,931 + 7,052 = 903,983 records.

## Data Engineering Implementation

### 1. Data Ingestion – Bronze Layer

- Integrated Kaggle API for dataset ingestion.
- Used Microsoft Fabric Data Factory pipeline.
- Stored raw complaint data in the Lakehouse.
- Preserved the original source data.

### 2. Data Cleaning – Silver Layer

Implemented PySpark transformations covering:

- Data profiling and complaint ID uniqueness checks.
- Date validation and quarantine handling.
- Product and sub-product standardization.
- Issue and sub-issue mapping.
- Company name cleaning.
- ZIP code validation.
- Missing-value investigation and handling.
- Preservation of original source values where required.

### 3. Data Modelling – Gold Layer

Created a Star Schema using Microsoft Fabric Warehouse.

**Dimension Tables**
- dim_date
- dim_product
- dim_issue
- dim_company
- dim_location
- dim_channel
- dim_response

**Fact Table**
- fact_complaint

Implemented SQL stored procedures to populate the Gold layer.

## Power BI Reporting

Developed a three-page analytical report.

### Page 1: Complaint Overview
- Total complaints
- Timely response percentage
- Consumer dispute percentage
- Average days to send complaints
- Year and month analysis

### Page 2: Complaint Drivers
- Top complaint issues
- Company concentration
- Submission channels
- Complaint driver analysis

### Page 3: Response and Resolution
- Dispute analysis by response outcome
- Company performance
- Company scorecard

## Pipeline Automation

Developed an end-to-end pipeline connecting:

1. Data ingestion.
2. Bronze-to-Silver transformation.
3. Lakehouse SQL analytics endpoint refresh.
4. Gold layer loading through stored procedures.

Used pipeline run history for execution monitoring and troubleshooting.

## DEV-to-PROD Deployment

Implemented a staged deployment process using Microsoft Fabric Deployment Pipelines.

- Deployed ingestion and Silver processing components.
- Deployed dependent Warehouse and reporting components.
- Validated Production item references.
- Troubleshot and corrected a Production SQL stored procedure reference issue.
- Executed the Production pipeline after resolving the issue.

## Technologies Used

- Microsoft Fabric
- Fabric Lakehouse
- Fabric Warehouse
- PySpark
- Python
- SQL
- Data Factory Pipelines
- Power BI
- DAX
- Semantic Models
- Kaggle API
- Deployment Pipelines

## Data Sources

- [CFPB Consumer Complaint Database](https://www.consumerfinance.gov/data-research/consumer-complaints/)
- [Kaggle Consumer Complaints Dataset](https://www.kaggle.com/datasets/sebastianwill/consumer-complaints)

---

**Project Focus:** End-to-End Data Engineering | Medallion Architecture | Dimensional Modelling | Data Quality | Business Intelligence
