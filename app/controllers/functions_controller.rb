class FunctionsController < ApplicationController
    def actuate_truck
        
        tesla_access_token = session[:tesla_access_token]
        vehicle_id = session[:tesla_vehicle_id]
        url = "https://fleet-api.prd.na.vn.cloud.tesla.com/api/1/vehicles/#{vehicle_id}/command/actuate_trunk"
        response = Faraday.post(url) do |req|
            req.headers["Authorization"] = "Bearer #{tesla_access_token}"
            req.headers["Content-Type"]  = "application/json"
            req.body = {
                "which_trunk": "front"
            }.to_json
        end

        render plain: "Trunk actuate function was called! #{response.body}"
    end

    def service_data
        tesla_access_token = session[:tesla_access_token]
        vehicle_id = session[:tesla_vehicle_id]

        url = "https://fleet-api.prd.na.vn.cloud.tesla.com/api/1/vehicles/#{vehicle_id}/service_data"
        
        response = Faraday.get(url) do |req|
            req.headers["Authorization"] = "Bearer #{tesla_access_token}"
            req.headers["Accept"]  = "application/json"
        end

        render plain: "service_data status=#{status} #{response.body}"
    end

    def products
        token = session[:tesla_access_token]

        response = Faraday.get("https://fleet-api.prd.na.vn.cloud.tesla.com/api/1/products") do |req|
            req.headers["Authorization"] = "Bearer #{token}"
            req.headers["Accept"] = "application/json"
        end

        parsed = JSON.parse(response.body)
        energy_product = parsed["response"][1]

        session[:tesla_energy_site_id] = energy_product["energy_site_id"]
        session[:tesla_energy_id] = energy_product["id"]
        session[:tesla_energy_type] = energy_product["resource_type"]
        session[:tesla_energy_name] = energy_product["site_name"]
        
        render plain: "Saved energy product:\n" \
        "site_id=#{session[:tesla_energy_site_id]}\n" \
        "id=#{session[:tesla_energy_id]}\n" \
        "type=#{session[:tesla_energy_type]}\n" \
        "name=#{session[:tesla_energy_name]}"
    end

    def energy_history
        energy_site_id = session[:tesla_energy_site_id]
        token = session[:tesla_access_token]

        # Tesla expects RFC3339 timestamps (includes the 'T')
        end_date = Time.now.utc.iso8601
        start_date = 7.days.ago.utc.iso8601

        period = "day"
        time_zone = "UTC"

        url = "https://fleet-api.prd.na.vn.cloud.tesla.com/api/1/energy_sites/#{energy_site_id}/calendar_history?kind=energy&start_date=#{start_date}&end_date=#{end_date}&period=#{period}&time_zone=#{time_zone}"
        url = "https://fleet-api.prd.na.vn.cloud.tesla.com/api/1/energy_sites/#{energy_site_id}/calendar_history?kind=energy&period=#{period}&end_date=#{end_date}&time_zone=#{time_zone}"
        response = Faraday.get(url) do |req|
            req.headers["Authorization"] = "Bearer #{token}"
            req.headers["Accept"] = "application/json"
        end

        parsed = JSON.parse(response.body)
        render plain: JSON.pretty_generate(parsed)
    end

    def vehicle_data
        tesla_access_token = session[:tesla_access_token]
        vehicle_id = session[:tesla_vehicle_id]

        url = "https://fleet-api.prd.na.vn.cloud.tesla.com/api/1/vehicles/#{vehicle_id}/vehicle_data"

        response = Faraday.get(url) do |req|
            req.headers["Authorization"] = "Bearer #{tesla_access_token}"
            req.headers["Accept"] = "application/json"
        end
        
        parsed = JSON.parse(response.body)
        vehicle = parsed["response"]

        charge_state = vehicle["charge_state"]
        climate_state = vehicle["climate_state"]
        vehicle_state = vehicle["vehicle_state"]
        drive_state = vehicle["drive_state"]

        battery_percent = charge_state["battery_level"]
        rated_range_mi = charge_state["battery_range"]
        est_range_mi = charge_state["est_battery_range"]
        minutes_to_full = charge_state["minutes_to_full_charge"]
        charging_state = charge_state["charging_state"]
        charge_limit = charge_state["charge_limit_soc"]

        inside_temp_c = climate_state["inside_temp"]
        outside_temp_c = climate_state["outside_temp"]

        odometer_mi = vehicle_state["odometer"]
        locked = vehicle_state["locked"]
        sentry_mode = vehicle_state["sentry_mode"]

        # latitude = drive_state["latitude"]
        # longitude = drive_state["longitude"]

        latitude = 3
        longitude = 3

        session[:battery_percent] = battery_percent
        session[:rated_range_mi] = rated_range_mi
        session[:est_range_mi] = est_range_mi
        session[:minutes_to_full] = minutes_to_full
        session[:charging_state] = charging_state
        session[:charge_limit] = charge_limit
        session[:inside_temp_c] = inside_temp_c
        session[:outside_temp_c] = outside_temp_c
        session[:odometer_mi] = odometer_mi
        session[:locked] = locked
        session[:sentry_mode] = sentry_mode
        session[:latitude] = latitude
        session[:longitude] = longitude

        redirect_to "/dashboard"
    end
end
