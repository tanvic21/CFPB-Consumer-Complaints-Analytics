ALTER PROCEDURE gold.sp_load_gold
AS
BEGIN
    SET NOCOUNT ON;

    --------------------------------------------------
    -- 1. Clear Gold tables
    --------------------------------------------------
    TRUNCATE TABLE gold.fact_complaint;
    TRUNCATE TABLE gold.dim_response;
    TRUNCATE TABLE gold.dim_channel;
    TRUNCATE TABLE gold.dim_location;
    TRUNCATE TABLE gold.dim_company;
    TRUNCATE TABLE gold.dim_issue;
    TRUNCATE TABLE gold.dim_product;
    TRUNCATE TABLE gold.dim_date;

    --------------------------------------------------
    -- 2. Load Date Dimension
    --------------------------------------------------
    DECLARE @min_date DATE;
    DECLARE @max_date DATE;

    SELECT
        @min_date = MIN(date_value),
        @max_date = MAX(date_value)
    FROM
    (
        SELECT date_received AS date_value
        FROM [LH_cfpb_complaints].[silver].[consumer_complaints]

        UNION ALL

        SELECT date_sent_to_company AS date_value
        FROM [LH_cfpb_complaints].[silver].[consumer_complaints]
    ) AS d;

    INSERT INTO gold.dim_date
    (
        date_key, full_date, year_number, quarter_number,
        quarter_name, month_number, month_name, year_month,
        day_number, day_name
    )
    SELECT
        CAST(FORMAT(calendar_date, 'yyyyMMdd') AS INT),
        calendar_date,
        YEAR(calendar_date),
        DATEPART(QUARTER, calendar_date),
        CONCAT('Q', DATEPART(QUARTER, calendar_date)),
        MONTH(calendar_date),
        DATENAME(MONTH, calendar_date),
        FORMAT(calendar_date, 'yyyy-MM'),
        DAY(calendar_date),
        DATENAME(WEEKDAY, calendar_date)
    FROM
    (
        SELECT CAST(DATEADD(DAY, value, @min_date) AS DATE)
            AS calendar_date
        FROM GENERATE_SERIES
        (
            0,
            DATEDIFF(DAY, @min_date, @max_date)
        )
    ) AS d;

    --------------------------------------------------
    -- 3. Load Product Dimension
    --------------------------------------------------
    INSERT INTO gold.dim_product
    (product, product_standardized, sub_product, sub_product_standardized)
    SELECT DISTINCT
        product, product_standardized, sub_product, sub_product_standardized
    FROM [LH_cfpb_complaints].[silver].[consumer_complaints];

    --------------------------------------------------
    -- 4. Load Issue Dimension
    --------------------------------------------------
    INSERT INTO gold.dim_issue
    (issue, issue_standardized, sub_issue, sub_issue_standardized)
    SELECT DISTINCT
        issue, issue_standardized, sub_issue, sub_issue_standardized
    FROM [LH_cfpb_complaints].[silver].[consumer_complaints];

    --------------------------------------------------
    -- 5. Load Company Dimension
    --------------------------------------------------
    INSERT INTO gold.dim_company
    (company, company_clean)
    SELECT DISTINCT company, company_clean
    FROM [LH_cfpb_complaints].[silver].[consumer_complaints];

    --------------------------------------------------
    -- 6. Load Location Dimension
    --------------------------------------------------
    INSERT INTO gold.dim_location
    (state, zip_code)
    SELECT DISTINCT state, zip_code
    FROM [LH_cfpb_complaints].[silver].[consumer_complaints];

    --------------------------------------------------
    -- 7. Load Channel Dimension
    --------------------------------------------------
    INSERT INTO gold.dim_channel
    (submitted_via)
    SELECT DISTINCT submitted_via
    FROM [LH_cfpb_complaints].[silver].[consumer_complaints];

    --------------------------------------------------
    -- 8. Load Response Dimension
    --------------------------------------------------
    INSERT INTO gold.dim_response
    (
        company_public_repsonse,
        company_response_to_consumer,
        timely_response,
        consumer_disputed,
        consumer_consent_provided
    )
    SELECT DISTINCT
        company_public_response,
        company_response_to_consumer,
        timely_response,
        consumer_disputed,
        consumer_consent_provided
    FROM [LH_cfpb_complaints].[silver].[consumer_complaints];

    --------------------------------------------------
    -- 9. Load Fact Complaint
    --------------------------------------------------
    INSERT INTO gold.fact_complaint
    (
        complaint_id, received_date_key, sent_date_key,
        product_key, issue_key, company_key, location_key,
        channel_key, response_key, tags, days_to_send,
        complaint_count
    )
    SELECT
        s.complaint_id,
        CAST(FORMAT(s.date_received, 'yyyyMMdd') AS INT),
        CAST(FORMAT(s.date_sent_to_company, 'yyyyMMdd') AS INT),
        p.product_key,
        i.issue_key,
        c.company_key,
        l.location_key,
        ch.channel_key,
        r.response_key,
        s.tags,
        DATEDIFF(DAY, s.date_received, s.date_sent_to_company),
        1
    FROM [LH_cfpb_complaints].[silver].[consumer_complaints] AS s

    INNER JOIN gold.dim_product AS p
        ON s.product = p.product
        AND s.product_standardized = p.product_standardized
        AND (s.sub_product = p.sub_product OR
             (s.sub_product IS NULL AND p.sub_product IS NULL))
        AND (s.sub_product_standardized = p.sub_product_standardized OR
             (s.sub_product_standardized IS NULL AND p.sub_product_standardized IS NULL))

    INNER JOIN gold.dim_issue AS i
        ON s.issue = i.issue
        AND s.issue_standardized = i.issue_standardized
        AND (s.sub_issue = i.sub_issue OR
             (s.sub_issue IS NULL AND i.sub_issue IS NULL))
        AND (s.sub_issue_standardized = i.sub_issue_standardized OR
             (s.sub_issue_standardized IS NULL AND i.sub_issue_standardized IS NULL))

    INNER JOIN gold.dim_company AS c
        ON s.company = c.company
        AND s.company_clean = c.company_clean

    INNER JOIN gold.dim_location AS l
        ON (s.state = l.state OR (s.state IS NULL AND l.state IS NULL))
        AND (s.zip_code = l.zip_code OR (s.zip_code IS NULL AND l.zip_code IS NULL))

    INNER JOIN gold.dim_channel AS ch
        ON s.submitted_via = ch.submitted_via

    INNER JOIN gold.dim_response AS r
        ON (s.company_public_response = r.company_public_repsonse OR
            (s.company_public_response IS NULL AND r.company_public_repsonse IS NULL))
        AND s.company_response_to_consumer = r.company_response_to_consumer
        AND s.timely_response = r.timely_response
        AND (s.consumer_disputed = r.consumer_disputed OR
             (s.consumer_disputed IS NULL AND r.consumer_disputed IS NULL))
        AND (s.consumer_consent_provided = r.consumer_consent_provided OR
             (s.consumer_consent_provided IS NULL AND r.consumer_consent_provided IS NULL));

END;



SELECT
    CASE
        WHEN CHARINDEX(
            'lh_cfpb_complaints.silver.consumer_complaints',
            definition
        ) > 0
        THEN 'OLD REFERENCE FOUND'
        WHEN CHARINDEX(
            '[LH_cfpb_complaints].[silver].[consumer_complaints]',
            definition
        ) > 0
        THEN 'UPDATED SUCCESSFULLY'
        ELSE 'REFERENCE NOT FOUND'
    END AS verification_status
FROM sys.sql_modules
WHERE object_id = OBJECT_ID('gold.sp_load_gold');
