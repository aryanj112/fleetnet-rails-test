Rails.application.routes.draw do
  get "home/index"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check
  root "home#index" 
  get "auth/callback", to: "tesla_auth#callback"
  get "auth/tesla", to: "tesla_auth#start"
  post "auth/tesla/register_partner", to: "tesla_auth#register_partner"
  post "functions/actuate_truck", to: "functions#actuate_truck"
  get "functions/service_data", to: "functions#service_data"
  get "functions/products", to: "functions#products"
  get "functions/energy_history", to: "functions#energy_history"
  get "functions/vehicle_data" => "functions#vehicle_data"
  get "/dashboard", to: "tesla_auth#dashboard"
  # ARYANS COMMENTS: this is the basic routing to do with controllers in ruby
  # THE TESLA CALLBACK TAKES THE URL AND THEN REDIRECTS TO Tesla_auth and specifically the call back functions

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
