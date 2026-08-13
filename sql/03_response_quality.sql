-- Q3: Is Wells Fargo slower or lower-quality in how it responds to complaints
-- than peers? Two angles: (a) timeliness, (b) how complaints get resolved.

-- 3a. Timely response rate by bank
-- Note: this turned out NOT to be a differentiator (~100% across all banks),
-- since untimely responses trigger regulatory penalties under CFPB rules.
SELECT
    company AS bank,
    COUNT(*) AS total_complaints,
    SUM(CASE WHEN timely_response = 'Yes' THEN 1 ELSE 0 END) AS timely_count,
    ROUND(
        100.0 * SUM(CASE WHEN timely_response = 'Yes' THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS pct_timely
FROM complaints
WHERE company IN ('Wells Fargo', 'Chase', 'Citibank', 'Bank of America', 'PNC')
  AND date_received BETWEEN '2025-09-01' AND '2026-07-31'
GROUP BY company
ORDER BY pct_timely DESC;

-- 3b. Resolution type mix by bank
-- This is the real finding: Chase resolves 85.4% of complaints with
-- "Closed with explanation" (no relief) vs. Bank of America at 65.3%.
SELECT
    company AS bank,
    company_response_to_consumer,
    COUNT(*) AS complaint_count,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY company),
        1
    ) AS pct_of_bank_total
FROM complaints
WHERE company IN ('Wells Fargo', 'Chase', 'Citibank', 'Bank of America', 'PNC')
  AND date_received BETWEEN '2025-09-01' AND '2026-07-31'
GROUP BY company, company_response_to_consumer
ORDER BY company, complaint_count DESC;
