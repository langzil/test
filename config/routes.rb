Rails.application.routes.draw do
  root "events#index"

  devise_for :users, controllers: {
  omniauth_callbacks: "users/omniauth_callbacks"
  }
  devise_scope :user do
    get "users/sign_in",  to: "users/sessions#new",     as: :new_user_session
    get "users/sign_out", to: "users/sessions#destroy", as: :destroy_user_session
  end

  resources :events
  get "/profile", to: "users#show", as: :user_profile
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  #Admin-only routes
  namespace :admins do
    resources :attendances
  end 
  
  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

end