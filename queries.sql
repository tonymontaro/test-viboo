-- A unit has too few reported thermostat datapoints (less than 3 per thermostat in the past 2h)
WITH expected_counts AS (
    SELECT
        unit_id,
        COUNT(DISTINCT device_id) AS thermostat_count,
        3 * COUNT(DISTINCT device_id) AS num_expected
    FROM
        device_metadata
    WHERE
        device_type = 'Thermostat'
    GROUP BY
        unit_id
    HAVING
        COUNT(DISTINCT device_id) > 1 -- exclude units with only one thermostat
),
actual_counts AS (
    SELECT
        dm.unit_id,
        COUNT(*) AS num_actual
    FROM
        device_thermostat_timeseries AS dts
        JOIN device_metadata AS dm ON dts.device_id = dm.device_id
        JOIN expected_counts AS ec ON dm.unit_id = ec.unit_id -- only count for units in expected_counts
    WHERE
        $ __timeFilter(dts.datetime)
    GROUP BY
        dm.unit_id
),
ratios AS (
    SELECT
        ec.unit_id,
        CASE WHEN ec.num_expected > 0 THEN
            COALESCE(ac.num_actual, 0)::float / ec.num_expected
        ELSE
            NULL
        END AS actual_to_expected_ratio
    FROM
        expected_counts ec
        LEFT JOIN actual_counts ac ON ec.unit_id = ac.unit_id
)
SELECT
    r.unit_id,
    u.unit_name,
    sam.system_id,
    r.actual_to_expected_ratio
FROM
    ratios r
    JOIN unit_metadata u ON r.unit_id = u.unit_id
    JOIN system_account_metadata sam ON u.system_account_id = sam.system_account_id
WHERE
    u.service_status = TRUE
ORDER BY
    u.unit_name;

