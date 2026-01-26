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

        # Debug helpers
        status  = response.status
        body    = response.body.to_s
        ct      = response.headers["content-type"].to_s

        # Try to pretty-print JSON if possible
        pretty = begin
            JSON.pretty_generate(JSON.parse(body))
        rescue
            body
        end

        render plain: "service_data status=#{status}\ncontent-type=#{ct}\n\n#{pretty}"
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
        session[:tesla_energy_id]      = energy_product["id"]
        session[:tesla_energy_type]    = energy_product["resource_type"]
        session[:tesla_energy_name]    = energy_product["site_name"]

        render plain: "Saved energy product:\n" \
        "site_id=#{session[:tesla_energy_site_id]}\n" \
        "id=#{session[:tesla_energy_id]}\n" \
        "type=#{session[:tesla_energy_type]}\n" \
        "name=#{session[:tesla_energy_name]}"
       
    end
end
