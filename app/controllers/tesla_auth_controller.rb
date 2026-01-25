require "securerandom"

class TeslaAuthStart < ApplicationController

    def start
        state = SecureRandom.hex(16)
        session[:tesla_oauth_state] = state
        params = {
            response_type: "code",
            client_id: ENV.fetch("TESLA_CLIENT_ID"),
            redirect_uri: ENV.fetch("TESLA_REDIRECT_URI"),
            scope: ENV.fetch("TESLA_SCOPE"),
            state: state
        }
        authorize_url = "#{ENV.fetch("TESLA_AUTHORIZE_URL")}?#{params.to_query}"
        redirect_to authorize_url, allow_other_host: true
    end

    def callback
        @code  = params[:code]
        @state = params[:state]
        @error = params[:error]
    end
end
