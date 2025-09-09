use Analysis;

describe clean_data;

ALTER TABLE CLEAN_DATA
MODIFY AD_ID VARCHAR(20) ,
MODIFY Campaign_Name VARCHAR(50) ,
MODIFY AD_DATE DATE ,
MODIFY LOCATION varchar(50);



-- 1. OVERVIEW METRICS (Enhanced with averages)
SELECT 
    COUNT(DISTINCT Campaign_Name) AS total_campaigns,
    COUNT(DISTINCT Ad_ID) AS total_ads,
    SUM(Conversions) AS total_conversions,
    ROUND(SUM(Sale_Amount), 2) AS total_sales,
    ROUND(AVG(Sale_Amount), 2) AS avg_sales_per_ad,
    ROUND(SUM(Cost), 2) AS total_cost,
    ROUND((SUM(Sale_Amount) - SUM(Cost)) / SUM(Cost) * 100, 2) AS overall_roi_percent
FROM clean_data;

-- 2. CAMPAIGN PERFORMANCE RANKING (Enhanced)
SELECT 
    Campaign_Name,
    COUNT(Ad_ID) AS total_ads,
    SUM(Clicks) AS total_clicks,
    SUM(Conversions) AS total_conversions,
    ROUND(SUM(Cost), 2) AS total_cost,
    ROUND(SUM(Sale_Amount), 2) AS total_revenue,
    ROUND(SUM(Sale_Amount) - SUM(Cost), 2) AS net_profit,
    ROUND((SUM(Sale_Amount) - SUM(Cost)) / SUM(Cost) * 100, 2) AS roi_percent,
    ROUND(SUM(Cost) / SUM(Conversions), 2) AS cost_per_conversion,
    ROUND(SUM(Conversions) * 100.0 / SUM(Clicks), 2) AS conversion_rate
FROM clean_data
WHERE Conversions > 0  -- Only campaigns with conversions
GROUP BY Campaign_Name
ORDER BY roi_percent DESC;

-- ===== NEW ADVANCED ANALYSIS =====

-- 3. CUSTOMER ACQUISITION COST (CAC) BY CAMPAIGN
SELECT 
    Campaign_Name,
    ROUND(SUM(Cost) / SUM(Conversions), 2) AS customer_acquisition_cost,
    SUM(Conversions) AS customers_acquired,
    ROUND(SUM(Sale_Amount) / SUM(Conversions), 2) AS avg_revenue_per_customer,
    CASE 
        WHEN SUM(Cost) / SUM(Conversions) < 100 THEN 'Low CAC'
        WHEN SUM(Cost) / SUM(Conversions) < 300 THEN 'Medium CAC'
        ELSE 'High CAC'
    END AS cac_category
FROM clean_data
WHERE Conversions > 0
GROUP BY Campaign_Name
ORDER BY customer_acquisition_cost;

-- 4. DEVICE PERFORMANCE DEEP DIVE
SELECT 
    Device,
    COUNT(DISTINCT Campaign_Name) AS campaigns_run,
    SUM(Impressions) AS total_impressions,
    SUM(Clicks) AS total_clicks,
    SUM(Conversions) AS total_conversions,
    ROUND(SUM(Clicks) * 100.0 / SUM(Impressions), 2) AS ctr_percent,
    ROUND(SUM(Conversions) * 100.0 / SUM(Clicks), 2) AS conversion_rate,
    ROUND(SUM(Cost) / SUM(Clicks), 2) AS avg_cpc,
    ROUND((SUM(Sale_Amount) - SUM(Cost)) / SUM(Cost) * 100, 2) AS roi_percent
FROM clean_data
GROUP BY Device
ORDER BY roi_percent DESC;

-- 5. GEOGRAPHIC PERFORMANCE ANALYSIS
SELECT 
    Location,
    COUNT(DISTINCT Campaign_Name) AS unique_campaigns,
    SUM(Conversions) AS total_conversions,
    ROUND(SUM(Sale_Amount), 2) AS total_revenue,
    ROUND(SUM(Cost), 2) AS total_cost,
    ROUND(SUM(Sale_Amount) - SUM(Cost), 2) AS net_profit,
    ROUND(SUM(Sale_Amount) / SUM(Cost), 2) AS revenue_cost_ratio,
    ROUND(SUM(Conversions) * 100.0 / SUM(Clicks), 2) AS conversion_rate
FROM clean_data
GROUP BY Location
HAVING SUM(Conversions) > 10  -- Only locations with significant activity
ORDER BY net_profit DESC
LIMIT 10;

-- 6. SEASONAL TRENDS ANALYSIS
SELECT 
    Quarter,
    Month,
    COUNT(DISTINCT Ad_ID) AS ads_run,
    SUM(Cost) AS total_spend,
    SUM(Sale_Amount) AS total_revenue,
    SUM(Conversions) AS total_conversions,
    ROUND(AVG(ROI), 2) AS avg_roi,
    ROUND(SUM(Conversions) * 100.0 / SUM(Clicks), 2) AS avg_conversion_rate
FROM clean_data
GROUP BY Quarter, Month
ORDER BY Quarter, Month;

-- 7. KEYWORD PERFORMANCE ANALYSIS
SELECT 
    Keyword,
    COUNT(DISTINCT Campaign_Name) AS campaigns_using_keyword,
    SUM(Clicks) AS total_clicks,
    SUM(Conversions) AS total_conversions,
    ROUND(SUM(Cost), 2) AS total_cost,
    ROUND(SUM(Sale_Amount), 2) AS total_revenue,
    ROUND(SUM(Conversions) * 100.0 / SUM(Clicks), 2) AS conversion_rate,
    ROUND((SUM(Sale_Amount) - SUM(Cost)) / SUM(Cost) * 100, 2) AS roi_percent
FROM clean_data
GROUP BY Keyword
HAVING SUM(Conversions) > 5  -- Keywords with meaningful conversions
ORDER BY roi_percent DESC
LIMIT 15;

-- 8. CAMPAIGN EFFICIENCY MATRIX
-- Categorize campaigns by performance quadrants
SELECT 
    Campaign_Name,
    SUM(Conversions) AS conversions,
    ROUND((SUM(Sale_Amount) - SUM(Cost)) / SUM(Cost) * 100, 2) AS roi_percent,
    CASE 
        WHEN SUM(Conversions) >= 50 AND (SUM(Sale_Amount) - SUM(Cost)) / SUM(Cost) * 100 >= 200 
        THEN 'Stars (High Volume, High ROI)'
        WHEN SUM(Conversions) < 50 AND (SUM(Sale_Amount) - SUM(Cost)) / SUM(Cost) * 100 >= 200 
        THEN 'Cash Cows (Low Volume, High ROI)'
        WHEN SUM(Conversions) >= 50 AND (SUM(Sale_Amount) - SUM(Cost)) / SUM(Cost) * 100 < 200 
        THEN 'Question Marks (High Volume, Low ROI)'
        ELSE 'Dogs (Low Volume, Low ROI)'
    END AS performance_category
FROM clean_data
GROUP BY Campaign_Name
ORDER BY roi_percent DESC;

-- 9. DAY-OF-WEEK PERFORMANCE
SELECT 
    Day_of_Week,
    COUNT(Ad_ID) AS ads_count,
    SUM(Impressions) AS total_impressions,
    SUM(Clicks) AS total_clicks,
    SUM(Conversions) AS total_conversions,
    ROUND(SUM(Clicks) * 100.0 / SUM(Impressions), 2) AS avg_ctr,
    ROUND(SUM(Sale_Amount), 2) AS total_revenue,
    ROUND((SUM(Sale_Amount) - SUM(Cost)) / SUM(Cost) * 100, 2) AS roi_percent
FROM clean_data
GROUP BY Day_of_Week
ORDER BY total_revenue DESC;

-- 10. BUDGET ALLOCATION OPTIMIZATION
-- Show which campaigns deserve more/less budget
WITH campaign_metrics AS (
    SELECT 
        Campaign_Name,
        SUM(Cost) AS total_cost,
        SUM(Sale_Amount) AS total_revenue,
        SUM(Conversions) AS total_conversions,
        ROUND((SUM(Sale_Amount) - SUM(Cost)) / SUM(Cost) * 100, 2) AS roi_percent,
        ROUND(SUM(Cost) / SUM(Conversions), 2) AS cac
    FROM clean_data
    WHERE Conversions > 0
    GROUP BY Campaign_Name
)
SELECT 
    Campaign_Name,
    total_cost,
    total_revenue,
    total_conversions,
    roi_percent,
    cac,
    CASE 
        WHEN roi_percent > 300 AND cac < 200 THEN 'INCREASE BUDGET (+50%)'
        WHEN roi_percent > 200 AND cac < 300 THEN 'INCREASE BUDGET (+25%)'
        WHEN roi_percent BETWEEN 100 AND 200 THEN 'MAINTAIN BUDGET'
        WHEN roi_percent BETWEEN 50 AND 100 THEN 'REDUCE BUDGET (-25%)'
        ELSE 'PAUSE CAMPAIGN'
    END AS budget_recommendation
FROM campaign_metrics
ORDER BY roi_percent DESC;

-- 11. COHORT ANALYSIS - Customer Value by Acquisition Month
SELECT 
    Month AS acquisition_month,
    COUNT(DISTINCT Ad_ID) AS ads_run,
    SUM(Conversions) AS customers_acquired,
    ROUND(AVG(Sale_Amount), 2) AS avg_order_value,
    ROUND(SUM(Sale_Amount) / SUM(Conversions), 2) AS avg_customer_value,
    ROUND(SUM(Cost) / SUM(Conversions), 2) AS avg_acquisition_cost
FROM clean_data
WHERE Conversions > 0
GROUP BY Month
ORDER BY Month;

-- 12. FUNNEL ANALYSIS - Conversion at each stage
SELECT 
    'Total Impressions' AS stage,
    SUM(Impressions) AS count,
    100.0 AS percentage
FROM clean_data
UNION ALL
SELECT 
    'Total Clicks' AS stage,
    SUM(Clicks) AS count,
    ROUND(SUM(Clicks) * 100.0 / SUM(Impressions), 2) AS percentage
FROM clean_data
UNION ALL
SELECT 
    'Total Leads' AS stage,
    SUM(Leads) AS count,
    ROUND(SUM(Leads) * 100.0 / SUM(Impressions), 2) AS percentage
FROM clean_data
UNION ALL
SELECT 
    'Total Conversions' AS stage,
    SUM(Conversions) AS count,
    ROUND(SUM(Conversions) * 100.0 / SUM(Impressions), 2) AS percentage
FROM clean_data;