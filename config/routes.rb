Rails.application.routes.draw do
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
    resource :admin, only: [:show], controller: 'admin'
    resource :manager, only: [:show], controller: 'manager'
    resource :customer, only: [:show], controller: 'customer'
    resources :users, only: [:new, :create, :edit, :update, :destroy]
  end

  # /dashboard redirects to /dashboard/customer
  get 'dashboard', to: redirect('/dashboard/customer')

  # Defines the root path route ("/")
  root "pages#home"


  get "/landing", to: "landing_pages#show", as: :landing

  # text-based report page
  get "/reports/landing_geo",
    to: "reports#landing_geo",
    as: :landing_geo_report

  get "reports/registrations_by_location",
    to: "registration_reports#registrations_by_location",
    as: :registrations_by_location_report


  resources :faqs, only: [:index, :new, :create, :edit, :update, :destroy] do
    member do
      post :increment_click
      patch :toggle_visibility
    end
  end

end