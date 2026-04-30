# frozen_string_literal: true

Rails.application.routes.draw do
  resource :interests, only: %i[new create]

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html
  devise_for :users, controllers: {
    registrations: 'registrations'
  }
  # Dashboards
  namespace :dashboard do
    resource :admin, only: [:show], controller: 'admin' do
      get 'journey/:id', to: 'admin#journey', as: :journey
    end
    resource :manager, only: [:show], controller: 'manager'
    resource :customer, only: [:show], controller: 'customer' do
      patch :update_reminders
      get :plans
      get :checkout
      get :cancel, to: 'customer#cancel'
      post :checkout
      delete :dismiss_deletions
    end
    resources :charters, only: %i[new create show edit update] do
      resources :goals, only: [:update], module: :charters
    end

    resources :groups, only: %i[new create show index destroy] do
      member do
        get :invite
        patch :regenerate_invite
        delete :remove_member
        post :warn_member
      end
      collection do
        get 'join/:token', to: 'groups#join', as: :join
      end
      resource :charter, only: %i[new create show edit update],
                         module: :groups, as: :group_charter
    end

    resources :check_ins, only: [:create] do
      member do
        patch :flag
      end
    end
    resource :account, only: %i[show edit], controller: 'account' do
      get :edit_name
      get :edit_email
      get :edit_password
      patch :update_name
      patch :update_email
      patch :update_password
      get :edit_reminders
      patch :update_reminders
    end

    resources :users, only: %i[new create edit update destroy] do
      member do
        patch :ban
      end
    end
  end

  # /dashboard redirects to /dashboard/customer
  # get 'dashboard', to: redirect('/dashboard/customer')
  get 'dashboard', to: 'pages#dashboard', as: :dashboard

  # Defines the root path route ("/")
  root 'pages#home'

  # define review controller
  resources :reviews, only: %i[index create] do
    member do # only members increment views and create requests
      patch :increment_views

      # admin authentication happens in the controller itself
      patch :toggle_visibility
      patch :update_priority
    end
  end

  get '/landing', to: 'landing_pages#show', as: :landing

  resources :faqs, only: %i[index new create edit update destroy] do
    member do
      post :increment_click
      patch :toggle_visibility
    end
  end

  resources :feature_events, only: [:create]

  resource :share, only: [:create], controller: 'feature_events'

  post 'pricing_interest/:plan',
       to: 'pricing_interests#track',
       as: :pricing_interest
end
