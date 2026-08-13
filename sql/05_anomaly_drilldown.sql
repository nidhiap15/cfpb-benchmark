-- Q5: Was there a month where Wells Fargo's complaint volume spiked
-- meaningfully above its own normal range, and if so, what drove it?

-- 5a. Monthly z-score for Wells Fargo volume (flags anomalous months)
WITH wf_monthly AS (
    SELECT
        strftime('%Y-%m', date_received) AS year_month,
        COUNT(*) AS complaint_count
    FROM complaints
    WHERE company = 'Wells Fargo'
      AND strftime('%Y-%m', date_received) BETWEEN '2025-09' AND '2026-07'
    GROUP BY strftime('%Y-%m', date_received)
),
stats AS (
    SELECT
        AVG(complaint_count) AS avg_monthly_count,
        -- sample standard deviation
        SQRT(
            SUM((complaint_count - (SELECT AVG(complaint_count) FROM wf_monthly))
                * (complaint_count - (SELECT AVG(complaint_count) FROM wf_monthly)))
            / (COUNT(*) - 1)
        ) AS stddev_count
    FROM wf_monthly
)
SELECT
    wf_monthly.year_month,
    wf_monthly.complaint_count,
    ROUND(stats.avg_monthly_count, 1) AS avg_monthly_count,
    ROUND((wf_monthly.complaint_count - stats.avg_monthly_count) / stats.stddev_count, 2) AS z_score
FROM wf_monthly, stats
ORDER BY wf_monthly.year_month;

-- 5b. Issue-level drilldown for the flagged spike month (March 2026, z = 1.48)
-- Compares March 2026 issue counts against each issue's typical monthly average
-- (across the other 10 months) to isolate what actually drove the spike.
WITH spike_month AS (
    SELECT issue, COUNT(*) AS spike_month_count
    FROM complaints
    WHERE company = 'Wells Fargo'
      AND strftime('%Y-%m', date_received) = '2026-03'
    GROUP BY issue
),
typical AS (
    SELECT issue, AVG(monthly_count) AS typical_monthly_count
    FROM (
        SELECT
            issue,
            strftime('%Y-%m', date_received) AS year_month,
            COUNT(*) AS monthly_count
        FROM complaints
        WHERE company = 'Wells Fargo'
          AND strftime('%Y-%m', date_received) BETWEEN '2025-09' AND '2026-07'
          AND strftime('%Y-%m', date_received) != '2026-03'
        GROUP BY issue, strftime('%Y-%m', date_received)
    )
    GROUP BY issue
)
SELECT
    spike_month.issue,
    spike_month.spike_month_count,
    ROUND(COALESCE(typical.typical_monthly_count, 0), 1) AS typical_monthly_count,
    ROUND(spike_month.spike_month_count - COALESCE(typical.typical_monthly_count, 0), 1) AS excess_complaints
FROM spike_month
LEFT JOIN typical ON spike_month.issue = typical.issue
ORDER BY excess_complaints DESC;
