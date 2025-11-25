SELECT
    rt.room_id,
    rt.unit_id
FROM
    vw_room_timeseries rt
JOIN device_metadata dm
    ON rt.room_id = dm.room_id
WHERE
    $__timeFilter(rt.datetime)
    AND rt.temperature_setpoint > 0
    AND dm.device_type = 'Thermostat'
GROUP BY
    rt.room_id,
    rt.unit_id
HAVING
    SUM(
        CASE
            WHEN rt.temperature_setpoint IS DISTINCT FROM rt.scheduled_setpoint THEN 1
            ELSE 0
        END
    )::float
    / COUNT(*) > 0.8;
