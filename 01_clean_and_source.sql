-- Step 1: clean the applications table (exact duplicates, messy source names)
CREATE OR REPLACE TABLE Hiring.applications_clean AS
SELECT DISTINCT
  application_id, job_id,
  LOWER(TRIM(source)) AS source,
  applied_date, ai_score, stage_reached
FROM Hiring.applications;

-- Step 2 (worked example): which source gives the most hires, and at what rate?
SELECT
  a.source,
  COUNT(*) AS applications,
  COUNTIF(o.offer_status = 'Accepted') AS hires,
  ROUND(100 * COUNTIF(o.offer_status = 'Accepted') / COUNT(*), 2) AS hire_rate_pct
FROM Hiring.applications_clean a
LEFT JOIN Hiring.offers o USING (application_id)
GROUP BY a.source
ORDER BY hire_rate_pct DESC;
