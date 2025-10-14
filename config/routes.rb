Rails.application.routes.draw do
  # Session routes
  get    'login',  to: 'session#new',     as: 'login'
  post   'login',  to: 'session#create'
  delete 'logout', to: 'session#destroy', as: 'logout'

  # Home/Dashboard
  root 'home#index'

  # Settings
  get 'settings', to: 'settings#index', as: 'settings'

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  # Defines the root path route ("/")
  # root "posts#index"
end
