WITH DeviceBattery AS (
    SELECT
        d.device_id,
        d.device_name,
        d.gateway_id,
        d.device_type,
        d.namespace,
        d.unit_id,
        u.unit_name,
        d.room_id,
        r.room_name,
        COALESCE(t.battery_percentage, s.battery_percentage) AS battery_percentage
    FROM
        public.device_metadata d
        JOIN public.unit_metadata u ON d.unit_id = u.unit_id
        JOIN public.room_metadata r ON d.room_id = r.room_id
        -- Join to the small “last recorded row” cache tables
        LEFT JOIN public.device_thermostat_last_recorded_row t ON t.device_id = d.device_id
            AND d.device_type = 'Thermostat'
        LEFT JOIN public.device_sensor_last_recorded_row s ON s.device_id = d.device_id
            AND d.device_type = 'Sensor'
    WHERE
        d.device_type IN ('Sensor', 'Thermostat')
        AND d.device_status IN ('OK', 'MISSING', 'UNKNOWN'))
SELECT
    device_id,
    device_name,
    unit_name,
    room_name,
    battery_percentage
FROM
    DeviceBattery
ORDER BY
    unit_name,
    room_name;

