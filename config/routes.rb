Rails.application.routes.draw do
  devise_for :users
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Dashboards
  namespace :dashboard do
    resource :admin, only: [:show], controller: 'admin'
    resource :manager, only: [:show], controller: 'manager'
    resource :customer, only: [:show], controller: 'customer'
  end

  # /dashboard redirects to /dashboard/customer
  get 'dashboard', to: redirect('/dashboard/customer')

  # Defines the root path route ("/")
  root "pages#home"

  # config/routes.rb
  resources :faqs, only: [:index, :new, :create] do
    post :increment_click, on: :member
  end

end


