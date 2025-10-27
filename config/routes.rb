Rails.application.routes.draw do
  # Session routes
  get    'login',  to: 'session#new',     as: 'login'
  post   'login',  to: 'session#create'
  delete 'logout', to: 'session#destroy', as: 'logout'

  # Home/Dashboard
  root 'home#index'

  # Settings
  get 'settings', to: 'settings#index', as: 'settings'

  # Characters - new/create don't need username in URL
  get  'characters/new', to: 'characters#new', as: 'new_character'
  post 'characters',     to: 'characters#create', as: 'characters'
  get 'characters/import', to: 'characters#new_import', as: 'import_character'
  post 'characters/import', to: 'characters#import'

  # Character routes with username and slug
  get    ':username/:slug',      to: 'characters#show',    as: 'character'
  get    ':username/:slug/edit', to: 'characters#edit',    as: 'edit_character'
  patch  ':username/:slug',      to: 'characters#update'
  put    ':username/:slug',      to: 'characters#update'
  delete ':username/:slug',      to: 'characters#destroy'

  # User routes with username
  get ':username', to: 'users#show', as: 'user'


  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  # Defines the root path route ("/")
  # root "posts#index"
end
