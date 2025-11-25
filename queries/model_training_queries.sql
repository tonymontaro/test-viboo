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
-- SELECT *, heating_schedule as combined_heating_schedule FROM room_user_input WHERE unit_id = '5';


