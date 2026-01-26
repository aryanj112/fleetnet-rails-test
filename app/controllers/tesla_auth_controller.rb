require "securerandom"
require "json"

class TeslaAuthController < ApplicationController
    skip_before_action :verify_authenticity_token, only: [:register_partner]
    def start
        state = SecureRandom.hex(16) # ?
        session[:tesla_oauth_state] = state # ?
        params = {
            response_type: "code",
            client_id: ENV.fetch("TESLA_CLIENT_ID"),
            redirect_uri: ENV.fetch("TESLA_REDIRECT_URI"),
            scope: ENV.fetch("TESLA_SCOPE"),
            state: state
        }
        authorize_url = "#{ENV.fetch("TESLA_AUTHORIZE_URL")}?#{params.to_query}"
        redirect_to authorize_url, allow_other_host: true
        # basically goes to the tesla auth and then sees if you want to allow it to use the vehicle data
    end

    def callback
        # .present checks if its not nil and not blank
        if params[:error].present?
            render plain: "The error we got from Tesla is #{params[:error]}", status: 400
            return
        end
        if params[:state] != session[:tesla_oauth_state]
            render plain: "Invalid state", status: 403
            return
        end
        # faraday is an http client package for ruby that allows you to make abstracted ruby http requests
        # the token request is the 3rd party token request we are doing from tesla
        token_request = Faraday.post(ENV.fetch("TESLA_TOKEN_URL")) do |req| 
            req.headers["Content-Type"] = "application/x-www-form-urlencoded"
            req.body = {
                grant_type: "authorization_code",
                client_id: ENV.fetch("TESLA_CLIENT_ID"),
                client_secret: ENV.fetch("TESLA_CLIENT_SECRET"),
                code: params[:code],
                redirect_uri: ENV.fetch("TESLA_REDIRECT_URI")
            }.to_query
        end

        
        parsed_token_request = JSON.parse(token_request.body)
        access_token = parsed_token_request["access_token"]

        # render plain: "3rd party token we got from tesla #{access_token}"
        
        # save token in the session so other routes can use later
        session[:tesla_access_token] = access_token
        
        output = Faraday.get("https://fleet-api.prd.na.vn.cloud.tesla.com/api/1/vehicles") do |req|
            req.headers["Authorization"] = "Bearer #{access_token}"
            req.headers["Accept"] = "application/json"
        end

        vehicles_json = JSON.parse(output.body)
        vehicle = vehicles_json["response"][0]

        # save important vehicle data
        session[:tesla_vehicle_id] = vehicle["id"]
        session[:tesla_vehicle_vin] = vehicle["vin"]
        session[:tesla_vehicle_display_name] = vehicle["display_name"]
        session[:tesla_vehicle_state] = vehicle["state"]
        session[:tesla_vehicle_access_type] = vehicle["access_type"]

        @vehicle = vehicle
    end

    def register_partner
        partner_token = params[:partner_token]
        response = Faraday.post(
            "https://fleet-api.prd.na.vn.cloud.tesla.com/api/1/partner_accounts"
        ) do |req|
            req.headers["Authorization"] = "Bearer #{partner_token}"
            req.headers["Content-Type"]  = "application/json"

            req.body = {
            domain: ENV.fetch("TESLA_DOMAIN")
            }.to_json
        end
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
        render plain: JSON.pretty_generate(parsed)
    end
end