Rails.application.routes.draw do
  namespace :api do
    resources :events, only: [ :index, :create, :show ] do
      resources :registrations, only: [ :create, :destroy ]
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
