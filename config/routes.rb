Rails.application.routes.draw do

  devise_for :users, controllers: {
  omniauth_callbacks: "users/omniauth_callbacks"
  }
  devise_scope :user do
    get "users/sign_in",  to: "users/sessions#new",     as: :new_user_session
    get "users/sign_out", to: "users/sessions#destroy", as: :destroy_user_session
  end

  authenticated :user do
    root to: "events#index", as: :authenticated_root
  end

  unauthenticated do
    root to: "users/sessions#new", as: :unauthenticated_root
  end

   namespace :admin do
    resources :attendances, only: [:index]
    get "attendances/users/:id", to: "attendances#details", as: :attendance_details
  end

  resources :events do
    member do
      post :check_in
    end
  end
  namespace :admin do
    resources :users, only: [:index, :update]
  end
  get "/profile", to: "users#show", as: :user_profile
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  #Admin-only routes
  # namespace :admins do
  #   resources :attendances
  # end 


  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # Uncomment these if you need PWA support
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
end