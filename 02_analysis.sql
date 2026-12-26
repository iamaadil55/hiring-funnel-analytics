-- Run 01_clean_and_source.sql first. All queries use the cleaned table.

-- 1. Applicants per job
SELECT j.job_id, j.job_title, j.department, COUNT(a.application_id) AS applicants
FROM Hiring.jobs j LEFT JOIN Hiring.applications_clean a USING (job_id)
GROUP BY j.job_id, j.job_title, j.department
ORDER BY applicants DESC;

-- 2. Hiring funnel
SELECT
  COUNT(*) AS applied,
  COUNTIF(stage_reached IN ('Shortlisted','Interviewed','Offered')) AS shortlisted,
  COUNTIF(stage_reached IN ('Interviewed','Offered')) AS interviewed,
  COUNTIF(stage_reached = 'Offered') AS offered
FROM Hiring.applications_clean;

-- 3. Offer acceptance by department
SELECT j.department, COUNT(*) AS offers_made,
  ROUND(100 * COUNTIF(o.offer_status = 'Accepted') / COUNT(*), 1) AS acceptance_pct
FROM Hiring.offers o
JOIN Hiring.applications_clean a USING (application_id)
JOIN Hiring.jobs j USING (job_id)
GROUP BY j.department
ORDER BY acceptance_pct DESC;

-- 4. Days from application to offer (accepted offers only)
SELECT j.department, COUNT(*) AS hires,
  ROUND(AVG(DATE_DIFF(o.offer_date, a.applied_date, DAY)), 1) AS avg_days_to_offer
FROM Hiring.offers o
JOIN Hiring.applications_clean a USING (application_id)
JOIN Hiring.jobs j USING (job_id)
WHERE o.offer_status = 'Accepted'
GROUP BY j.department
ORDER BY avg_days_to_offer DESC;

-- 5. AI score against outcomes
SELECT
  CASE WHEN ai_score IS NULL THEN '6. Missing'
       WHEN ai_score <= 50 THEN '1. 0-50'
       WHEN ai_score <= 60 THEN '2. 51-60'
       WHEN ai_score <= 70 THEN '3. 61-70'
       WHEN ai_score <= 80 THEN '4. 71-80'
       ELSE '5. 81-100' END AS score_band,
  COUNT(*) AS applications,
  ROUND(100 * COUNTIF(stage_reached <> 'Applied') / COUNT(*), 1) AS shortlist_pct,
  COUNTIF(stage_reached IN ('Interviewed','Offered')) AS interviewed,
  COUNTIF(o.offer_status = 'Accepted') AS hires,
  ROUND(100 * COUNTIF(o.offer_status = 'Accepted')
        / NULLIF(COUNTIF(stage_reached IN ('Interviewed','Offered')), 0), 1) AS hire_pct_of_interviewed
FROM Hiring.applications_clean a
LEFT JOIN Hiring.offers o USING (application_id)
GROUP BY score_band
ORDER BY score_band;
