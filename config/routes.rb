Rails.application.routes.draw do
  root "projects#index"

  resources :projects, only: [] do
    resources :sprints, only: [:index] do
      member do
        get :export
      end
    end
  end

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check
end
