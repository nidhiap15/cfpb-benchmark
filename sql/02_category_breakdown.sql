-- Q2: What product/category mix makes up each bank's complaints, and how does
-- Wells Fargo's mix differ from peers? (e.g. is WF over-indexed on any one product?)

SELECT
    company AS bank,
    product,
    COUNT(*) AS complaint_count,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY company),
        1
    ) AS pct_of_bank_total
FROM complaints
WHERE company IN ('Wells Fargo', 'Chase', 'Citibank', 'Bank of America', 'PNC')
  AND date_received BETWEEN '2025-09-01' AND '2026-07-31'
GROUP BY company, product
ORDER BY company, complaint_count DESC;
