-- Q4: Does Wells Fargo have geographic hot spots where it over- or
-- under-indexes on complaints relative to peer banks?

-- 4a. State breakdown, all banks (for the filterable map)
SELECT
    company AS bank,
    state,
    COUNT(*) AS complaint_count,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY company),
        2
    ) AS pct_of_bank_total
FROM complaints
WHERE company IN ('Wells Fargo', 'Chase', 'Citibank', 'Bank of America', 'PNC')
  AND date_received BETWEEN '2025-09-01' AND '2026-07-31'
  AND state IS NOT NULL
GROUP BY company, state
ORDER BY company, complaint_count DESC;

-- 4b. Wells Fargo state share vs. peer-average state share (percentage-point gap)
-- Positive gap = WF over-indexed vs. peers in that state.
WITH wf AS (
    SELECT state, COUNT(*) AS wf_count
    FROM complaints
    WHERE company = 'Wells Fargo'
      AND date_received BETWEEN '2025-09-01' AND '2026-07-31'
      AND state IS NOT NULL
    GROUP BY state
),
peers AS (
    SELECT state, COUNT(*) AS peer_count
    FROM complaints
    WHERE company IN ('Chase', 'Citibank', 'Bank of America', 'PNC')
      AND date_received BETWEEN '2025-09-01' AND '2026-07-31'
      AND state IS NOT NULL
    GROUP BY state
)
SELECT
    wf.state,
    wf.wf_count,
    ROUND(100.0 * wf.wf_count / (SELECT SUM(wf_count) FROM wf), 2) AS wf_pct,
    peers.peer_count,
    ROUND(100.0 * peers.peer_count / (SELECT SUM(peer_count) FROM peers), 2) AS peer_pct,
    ROUND(
        (100.0 * wf.wf_count / (SELECT SUM(wf_count) FROM wf))
        - (100.0 * peers.peer_count / (SELECT SUM(peer_count) FROM peers)),
        2
    ) AS pct_point_gap_vs_peers
FROM wf
JOIN peers ON wf.state = peers.state
ORDER BY pct_point_gap_vs_peers DESC;
