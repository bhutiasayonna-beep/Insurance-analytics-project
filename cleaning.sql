CREATE OR REPLACE TABLE `my-first-project-508219.Insurance_Analytics.Claims` AS WITH claims_clean AS (
  SELECT IDpol, 
  SUM(ClaimAmount) AS total_claim_amount, 
  From `my-first-project-508219.Insurance_Analytics.Claims`  
  Group By IDpol
)
SELECT
f.IDpol, 
f.DrivAge, 
CASE
WHEN f.DrivAge <25 Then '18-24'
WHEN f.DrivAge BETWEEN 25 AND 39 THEN '25-39'
WHEN f.DrivAGE BETWEEN 40 AND 59 THEN '40-59'
ELSE '60+'
END AS age_group, 
f.Area, 
f.Density, 
f.VehBrand,
f.VehAge,
f.BonusMalus, 
LEAST(f.Exposure, 1.0) AS exposure_clean, 
COALESCE(f.ClaimNb, 0) AS claim_nb, 
COALESCE(c.total_claim_amount, 0) AS claim_amount 
FROM my-first-project-508219.Insurance_Analytics.Policy f 
LEFT JOIN claims_clean c 
ON f.IDpol = c.IDpol 
WHERE f.Exposure > 0;


-- 1. Frequency vs. Severity by Area code
SELECT
    Area,
    COUNT(*) AS policies,
    ROUND(SUM(exposure_clean), 2) AS total_exposure_yrs,
    SUM(claim_nb) AS total_claims,
    ROUND(SUM(claim_amount), 2) AS total_incurred_loss,
    ROUND(SUM(claim_nb) / NULLIF(SUM(exposure_clean), 0), 4) AS claim_frequency,
    ROUND(SUM(claim_amount) / NULLIF(SUM(claim_nb), 0), 2) AS avg_claim_severity,
    ROUND(SUM(claim_amount) / NULLIF(SUM(exposure_clean), 0), 2) AS pure_premium
FROM `my-first-project-508219.Insurance_Analytics.Claims`
GROUP BY Area
ORDER BY pure_premium DESC;


-- 2. Check largest individual claim amounts (outlier check)
SELECT
    IDpol,
    age_group,
    Area,
    claim_nb,
    ROUND(claim_amount, 2) AS claim_amount
FROM `my-first-project-508219.Insurance_Analytics.Claims`
WHERE claim_amount > 0
ORDER BY claim_amount DESC
LIMIT 10;
