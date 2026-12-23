# Silver Layer – Data Cleaning and Transformation

## Overview

The Silver layer processes raw CFPB consumer complaint data from the Bronze layer using PySpark in Microsoft Fabric.

The objective is to improve data quality, standardize values, validate records and prepare reliable data for the Gold layer.

## Data Processing Activities

### 1. Data Profiling
- Analyzed the initial 903,983 complaint records.
- Checked complaint ID uniqueness.
- Investigated missing values and data inconsistencies.

### 2. Date Validation
- Identified 7,052 records where the date sent to the company was earlier than the date received.
- Moved these records into a quarantine dataset instead of guessing corrected dates.

### 3. Data Standardization
- Standardized product and sub-product categories.
- Applied issue and sub-issue mappings.
- Preserved original source values for traceability.

### 4. Data Cleaning
- Cleaned company names containing hidden spacing characters.
- Investigated missing values.
- Validated masked, shortened and malformed ZIP codes.

### 5. Data Reconciliation

| Dataset | Records |
|---|---:|
| Source | 903,983 |
| Silver | 896,931 |
| Quarantine | 7,052 |
| Total reconciled | 903,983 |

## Output

The cleaned complaint data is stored in the Silver Lakehouse table:

`silver.consumer_complaints`

Invalid date records are stored separately in the quarantine dataset.

## Technology

- Microsoft Fabric Lakehouse
- PySpark
- Python
- Data Factory Pipeline
