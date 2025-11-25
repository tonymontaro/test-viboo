-- get first_operation_status_semt, model_training_start, location_id, weather_location_id
-- SELECT first_operation_status_semt, model_training_start, um.location_id, weather_location_id
-- FROM unit_metadata um
-- JOIN location_data ld ON um.location_id=ld.location_id
-- WHERE unit_id='5';

-- For getting the 'periods' which we could cache.
-- SELECT datetime, service_status, operation_status, heating_season_status from unit_timeseries WHERE unit_id='5';

--  get zone_ids
-- SELECT DISTINCT zone_id FROM zone_metadata WHERE unit_id='5';

-- get_zone_metadata
-- SELECT * FROM device_metadata WHERE unit_id='5' and device_status='OK'and room_id in (select room_id from room_metadata where unit_id='5' and zone_id='bfe193799a824833b4xxyj')

-- get_zone_models
-- SELECT * FROM room_thermal_model WHERE unit_id='5' and room_id in (select room_id from room_metadata where unit_id='5' and zone_id='bfe193799a824833b4xxyj')

-- zone_room_user_input
SELECT *, heating_schedule as combined_heating_schedule FROM room_user_input WHERE unit_id = '5';

SELECT count(*) from device_metadata;


select dtt.device_id, datetime, valve_range, pi_heating_demand, valve_measured, configuration->'config'->'config'->>'codecId' AS device_model from device_thermostat_timeseries dtt
join device_metadata dm on dtt.device_id=dm.device_id
where datetime>'2025-11-10' and namespace='lorawan' and pi_heating_demand>99 and pi_heating_demand<>'NaN'
order by device_id, datetime desc;

-- select pi_heating_demand from device_thermostat_timeseries limit 10;

select * from device_metadata where device_id='70B3D52DD301AB8F';
select * from device_metadata where device_id='70B3D52DD301AE14';

select * from device_thermostat_timeseries where device_id='70B3D52DD301AE14' order by datetime desc;



select * from unit_metadata where unit_id='manual:cac40d74-8654-4b0d-814f-d4ec56546be5';



select dtt.device_id, datetime, valve_range, pi_heating_demand, valve_measured, configuration->'config'->'config'->>'codecId' AS device_model from device_thermostat_timeseries dtt
join device_metadata dm on dtt.device_id=dm.device_id
where datetime>'2025-11-10' and namespace='lorawan' and pi_heating_demand>99 and pi_heating_demand<>'NaN'
order by device_id, datetime desc;


SELECT DISTINCT ON (dtt.device_id)
dtt.device_id,
dtt.datetime,
dtt.valve_range,
dtt.pi_heating_demand,
dtt.valve_measured,
dm.configuration->'config'->'config'->>'codecId' AS device_model
FROM device_thermostat_timeseries dtt
JOIN device_metadata dm ON dtt.device_id = dm.device_id
WHERE dtt.datetime > '2025-11-10'
AND dm.namespace = 'lorawan'
AND dtt.pi_heating_demand > 99
AND dtt.pi_heating_demand <> 'NaN'::float
AND dtt.online = 1 -- exclude offline rows
ORDER BY dtt.device_id, dtt.datetime DESC;


SELECT DISTINCT ON (t.room_id)
    t.room_id,
    t.valve_setpoint,
    t.datetime,
    t.active_pre_heating
FROM public.vw_room_timeseries_and_predictions t
WHERE t.unit_id = 'manual:cac40d74-8654-4b0d-814f-d4ec56546be5'
  AND EXISTS (
      SELECT 1
      FROM public.device_metadata dm
      WHERE dm.device_status = 'OK'
        AND dm.room_id = 'fPdJ97EtMNQsg4a96Mzof8'
  )
  AND t.room_id = 'fPdJ97EtMNQsg4a96Mzof8'
  AND t.datetime BETWEEN NOW() - INTERVAL '2 days' AND NOW()
ORDER BY
    t.room_id,
    t.valve_setpoint IS NULL,
    t.datetime DESC;

select * from public.vw_room_timeseries_and_predictions where unit_id='manual:cac40d74-8654-4b0d-814f-d4ec56546be5' and room_id='fPdJ97EtMNQsg4a96Mzof8'  order by datetime DESC limit 10;

select * from public.vw_room_timeseries_and_predictions where unit_id='manual:cac40d74-8654-4b0d-814f-d4ec56546be5' and room_id='fPdJ97EtMNQsg4a96Mzof8'  order by datetime DESC limit 10;




SELECT
    t.room_id,
    t.valve_setpoint,
    t.datetime,
    t.active_pre_heating
FROM public.vw_room_timeseries_and_predictions t
WHERE t.unit_id = 'manual:cac40d74-8654-4b0d-814f-d4ec56546be5'
  AND EXISTS (
      SELECT 1
      FROM public.device_metadata dm
      WHERE dm.device_status = 'OK'
        AND dm.room_id = 'fPdJ97EtMNQsg4a96Mzof8'
  )
  AND t.room_id = 'fPdJ97EtMNQsg4a96Mzof8'
  AND t.datetime BETWEEN '2025-11-09 01:04:46.610093+00:00' AND '2025-11-12 17:44:46.610093+00:00'
ORDER BY
    t.room_id,
    t.valve_setpoint IS NULL,
    t.datetime DESC;

-- publisher.py: 24 (remove check), 45 set unit_ids=[], line 61 room_ids = ["fPdJ97EtMNQsg4a96Mzof8"]
-- if "fPdJ97EtMNQsg4a96Mzof8" not in room_ids:
--                         continue
-- system_api/lorawan_devices/mclimate.py: 232 predictive control or automatic mode.
select * from device_metadata where device_id='70B3D52DD30276E4';
select * from unit_metadata where unit_id='manual:3fc2fb73-fb7e-4616-8a66-621d3df8c7e3';




SELECT
    rt.room_id,
    rt.unit_id,
    CASE 
        WHEN (
            SUM(
                CASE
                    WHEN rt.temperature_setpoint IS DISTINCT FROM rt.scheduled_setpoint THEN 1
                    ELSE 0
                END
            )::float / COUNT(*)
        ) > 0.8
        THEN 1
        ELSE 0
    END AS alert_status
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
ORDER BY alert_status DESC;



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