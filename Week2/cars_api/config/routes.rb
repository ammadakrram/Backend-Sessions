Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check
  resource :health, only: :show
  namespace :api do
    namespace :v1 do
      resources :cars
      resources :dealers do
        get :cars, on: :member
      end
    end
  end
end
