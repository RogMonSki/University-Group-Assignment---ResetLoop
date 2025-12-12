Rails.application.routes.draw do  
  resource :interests, only: [:create]
  
  # devise_for :users
  # devise_for :users, controllers: {
  #   registrations: "users/registrations"
  # }
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html
  devise_for :users, controllers: {
    registrations: "registrations"
  }
  # Dashboards
  namespace :dashboard do
    resource :admin, only: [:show], controller: 'admin' do
      get 'journey/:id', to: 'admin#journey', as: :journey
    end
    resource :manager, only: [:show], controller: 'manager'
    resource :customer, only: [:show], controller: 'customer'
    resources :users, only: [:new, :create, :edit, :update, :destroy]
  end

  # /dashboard redirects to /dashboard/customer
  #get 'dashboard', to: redirect('/dashboard/customer')
  get 'dashboard', to: 'pages#dashboard', as: :dashboard

  # Defines the root path route ("/")
  root "pages#home"

  # define review controller
  resources :reviews, only: [:index] do
    member do # only members increment views and create requests
      patch :increment_views  
      post :create
      
      # admin authentication happens in the controller itself
      patch :toggle_visibility 
      patch :update_priority
    end
  end

  get "/landing", to: "landing_pages#show", as: :landing

  # text-based report page
  get "/reports/landing_geo",
      to: "reports#landing_geo",
      as: :landing_geo_report
  # ADD 'register_interest' into the 'pages'
  get 'register_interest', to: 'pages#register_interest', as: :register_interest
  post 'register_interest', to: 'pages#submit_interest', as: :submit_interest

  get "reports/registrations_by_location",
    to: "registration_reports#registrations_by_location",
    as: :registrations_by_location_report


  resources :faqs, only: [:index, :new, :create, :edit, :update, :destroy] do
    member do
      post :increment_click
      patch :toggle_visibility
    end
  end

  resources :feature_events, only: [:create]

  post '/share', to: 'shares#create', as: :share_feature

  post 'pricing_interest/:plan',
    to: 'pricing_interests#track',
    as: :pricing_interest

  get 'pricing_interest_report',
      to: 'pricing_interests#report',
      as: :pricing_interest_report

end
