Rails.application.routes.draw do
  get "messages/create"
  
  # Different roots for authenticated vs unauthenticated users
  authenticated :user do
    root "events#index", as: :authenticated_root
  end
  
  unauthenticated do
    root to: redirect('/users/sign_in')
  end

  devise_for :users, controllers: {
    omniauth_callbacks: "users/omniauth_callbacks"
  }
  devise_scope :user do
    get "users/sign_in",  to: "users/sessions#new",     as: :new_user_session
    get "users/sign_out", to: "users/sessions#destroy", as: :destroy_user_session
  end

  namespace :admin do
    resources :attendances, only: [:index]
    get "attendances/users/:id", to: "attendances#details", as: :attendance_details
  end

  # Only index and show for chatrooms - no create, edit, update, or destroy
  resources :chatrooms, only: [:index, :show] do
    resources :messages, only: [:create, :destroy] do
      member do
        post :flag
      end
    end
  end
  
  resources :events do
    member do
      post :check_in
    end
  end
  
  namespace :admin do
    resources :users, only: [:index, :update] do
      member do
        get :timeout_id
      end
    end
    resources :message_flags, only: [:index, :update, :destroy]
    resources :user_timeouts, only: [:create, :destroy]
  end
  
  get "/profile", to: "users#show", as: :user_profile
  patch "/profile/update_phone", to: "users#update_phone", as: :update_phone_profile

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # Help page route
  get 'help', to: 'help#index', as: 'help'
end