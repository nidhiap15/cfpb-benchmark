-- Q1: How has monthly complaint volume trended for Wells Fargo vs. peer banks?
-- Uses a window function (LAG) to compute month-over-month % change per bank.
-- Aug 2025 and Aug 2026 are excluded: both are partial months in the source pull
-- (data was pulled mid-month on both ends), which would otherwise create a
-- misleading artificial "drop" at the edges of the trend line.

SELECT
    company AS bank,
    strftime('%Y-%m', date_received) AS year_month,
    COUNT(*) AS complaint_count,
    LAG(COUNT(*)) OVER (
        PARTITION BY company
        ORDER BY strftime('%Y-%m', date_received)
    ) AS prev_month_count,
    ROUND(
        100.0 * (
            COUNT(*) - LAG(COUNT(*)) OVER (
                PARTITION BY company
                ORDER BY strftime('%Y-%m', date_received)
            )
        ) / LAG(COUNT(*)) OVER (
            PARTITION BY company
            ORDER BY strftime('%Y-%m', date_received)
        ),
        1
    ) AS pct_change_mom
FROM complaints
WHERE company IN ('Wells Fargo', 'Chase', 'Citibank', 'Bank of America', 'PNC')
  AND strftime('%Y-%m', date_received) BETWEEN '2025-09' AND '2026-07'
GROUP BY company, strftime('%Y-%m', date_received)
ORDER BY company, year_month;
