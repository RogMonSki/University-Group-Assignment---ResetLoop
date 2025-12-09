Rails.application.routes.draw do
  devise_for :users
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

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

  resources :faqs, only: [:index, :new, :create, :edit, :update, :destroy] do
    member do
      post :increment_click
      patch :toggle_visibility
    end
  end

  resources :feature_events, only: [:create]

  post '/share', to: 'shares#create', as: :share_feature


end

