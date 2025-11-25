-- counts per table in public schema
SELECT schemaname, tablename
FROM pg_catalog.pg_tables
WHERE schemaname = 'public'
ORDER BY schemaname, tablename;

DO $$
DECLARE
    r RECORD;
    sql TEXT;
BEGIN
    CREATE TEMP TABLE table_counts(table_name TEXT, row_count BIGINT);

    FOR r IN
        SELECT tablename
        FROM pg_catalog.pg_tables
        WHERE schemaname = 'public'
    LOOP
        sql := format('INSERT INTO table_counts SELECT %L, count(*) FROM public.%I;', r.tablename, r.tablename);
        EXECUTE sql;
    END LOOP;
END $$;

SELECT * FROM table_counts ORDER BY row_count DESC;



-- device_thermostat_timeseries	19934850
-- room_timeseries2	16337482
-- device_sensor_timeseries	8106448
-- room_valve_predictions	7652131
-- room_control_alerts	652312
-- control_kpis	159054
-- device_heatmeter_timeseries	16930
-- room_thermal_model	15174
-- unit_control_alerts	10726
-- room_occupancy_model	4325
-- model_control_alerts	3931
-- unit_timeseries	420
-- device_metadata	253
-- room_user_input	210
-- room_metadata	207
-- device_thermostat_last_recorded_row	170
-- device_sensor_last_recorded_row	73
-- zone_metadata	40
-- location_data	27
-- system_account_to_worker_mapping	24
-- room_user_input_audit	19
-- system_account_metadata	19
-- unit_metadata	17
-- extraordinary_schedules	10
-- relation_heatmeter_rooms	2
-- backup_room_thermal_model	1
-- device_sensor_timeseries2	0
-- device_thermostat_timeseries2	0



device_thermostat_timeseries	502117869
room_timeseries2	337715432
device_sensor_timeseries	155058116
room_valve_predictions	98524706
room_control_alerts	26066172
control_kpis	5183424
room_thermal_model	289759
unit_control_alerts	146255
model_control_alerts	142406
room_occupancy_model	75131
device_metadata	12058
device_thermostat_last_recorded_row	8840
device_heatmeter_timeseries	6666
room_user_input	4883
room_metadata	4668
unit_timeseries	3339
device_sensor_last_recorded_row	3050
extraordinary_schedules	1757
zone_metadata	543
unit_metadata	191
system_account_to_worker_mapping	145
system_account_metadata	145
location_data	129
relation_heatmeter_rooms	1
