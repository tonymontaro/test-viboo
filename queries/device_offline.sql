WITH DeviceOnlineStatus AS (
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
        GREATEST(COALESCE(MAX(tt.online), 0), COALESCE(MAX(ts.online), 0)) AS was_online_recently
    FROM
        public.device_metadata d
        JOIN public.unit_metadata u ON d.unit_id = u.unit_id
        JOIN public.room_metadata r ON d.room_id = r.room_id
        LEFT JOIN public.device_thermostat_timeseries tt ON d.device_id = tt.device_id
            AND $ __timeFilter(tt.datetime)
        LEFT JOIN public.device_sensor_timeseries ts ON d.device_id = ts.device_id
            AND $ __timeFilter(ts.datetime)
    WHERE
        d.device_type IN ('Sensor', 'Thermostat')
        AND d.device_status IN ('OK', 'MISSING', 'UNKNOWN')
    GROUP BY
        d.device_id,
        d.device_name,
        d.gateway_id,
        d.device_type,
        d.namespace,
        d.unit_id,
        u.unit_name,
        d.room_id,
        r.room_name
)
SELECT
    device_id,
    unit_id,
    gateway_id,
    device_name,
    unit_name,
    room_name,
    room_id,
    device_type,
    namespace,
    CASE WHEN was_online_recently = 1 THEN
        0
    ELSE
        1
    END AS alert_status
FROM
    DeviceOnlineStatus
ORDER BY
    unit_name,
    room_name;

-- SECOND PART:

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
        batt.battery_percentage
    FROM public.device_metadata d
    JOIN public.unit_metadata u 
      ON d.unit_id = u.unit_id
    JOIN public.room_metadata r 
      ON d.room_id = r.room_id
    
    -- Find the latest battery reading for each device
    LEFT JOIN LATERAL (
        SELECT battery_percentage
        FROM (
            SELECT battery_percentage, datetime
            FROM public.device_thermostat_timeseries
            WHERE device_id = d.device_id
              AND $__timeFilter(datetime)
              AND battery_percentage IS NOT NULL
            UNION ALL
            SELECT battery_percentage, datetime
            FROM public.device_sensor_timeseries
            WHERE device_id = d.device_id
              AND $__timeFilter(datetime)
              AND battery_percentage IS NOT NULL
        ) b
        ORDER BY b.datetime DESC
        LIMIT 1
    ) batt ON TRUE

    WHERE
        d.device_type IN ('Sensor', 'Thermostat')
        AND d.device_status IN ('OK', 'MISSING', 'UNKNOWN')
)
SELECT
    device_id,
    device_name,
    unit_name,
    room_name,
    battery_percentage
FROM DeviceBattery
ORDER BY unit_name, room_name;


----


WITH DeviceOnlineStatus AS (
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
        GREATEST(COALESCE(MAX(tt.online), 0), COALESCE(MAX(ts.online), 0)) AS was_online_recently
    FROM
        public.device_metadata d
        JOIN public.unit_metadata u ON d.unit_id = u.unit_id
        JOIN public.room_metadata r ON d.room_id = r.room_id
        LEFT JOIN public.device_thermostat_timeseries tt ON d.device_id = tt.device_id
            AND $ __timeFilter(tt.datetime)
        LEFT JOIN public.device_sensor_timeseries ts ON d.device_id = ts.device_id
            AND $ __timeFilter(ts.datetime)
    WHERE
        d.device_type IN ('Sensor', 'Thermostat')
        AND d.device_status IN ('OK', 'MISSING', 'UNKNOWN')
    GROUP BY
        d.device_id,
        d.device_name,
        d.gateway_id,
        d.device_type,
        d.namespace,
        d.unit_id,
        u.unit_name,
        d.room_id,
        r.room_name
)
SELECT
    device_id,
    unit_id,
    gateway_id,
    device_name,
    unit_name,
    room_name,
    room_id,
    device_type,
    namespace,
    CASE WHEN was_online_recently = 1 THEN
        0
    ELSE
        1
    END AS alert_status
FROM
    DeviceOnlineStatus
ORDER BY
    unit_name,
    room_name;

-- SECOND PART:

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
        batt.battery_percentage
    FROM public.device_metadata d
    JOIN public.unit_metadata u 
      ON d.unit_id = u.unit_id
    JOIN public.room_metadata r 
      ON d.room_id = r.room_id
    
    -- Find the latest battery reading for each device
    LEFT JOIN LATERAL (
        SELECT battery_percentage
        FROM (
            SELECT battery_percentage, datetime
            FROM public.device_thermostat_timeseries
            WHERE device_id = d.device_id
              AND datetime >= NOW() - INTERVAL '1 hour' AND datetime <= NOW()
              AND battery_percentage IS NOT NULL
            UNION ALL
            SELECT battery_percentage, datetime
            FROM public.device_sensor_timeseries
            WHERE device_id = d.device_id
              AND datetime >= NOW() - INTERVAL '1 hour' AND datetime <= NOW()
              AND battery_percentage IS NOT NULL
        ) b
        ORDER BY b.datetime DESC
        LIMIT 1
    ) batt ON TRUE

    WHERE
        d.device_type IN ('Sensor', 'Thermostat')
        AND d.device_status IN ('OK', 'MISSING', 'UNKNOWN')
)
SELECT
    device_id,
    device_name,
    unit_name,
    room_name,
    battery_percentage
FROM DeviceBattery
ORDER BY unit_name, room_name;
