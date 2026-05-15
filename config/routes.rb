# frozen_string_literal: true

Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html
  devise_for :users, controllers: {
    registrations: 'auth/registrations'
  }

  # Tutorial
  get '/tutorial/steps', to: 'tutorials#steps', as: :tutorial_steps
  patch '/tutorial/complete', to: 'tutorials#complete', as: :tutorial_complete

  # Public-facing routes
  root 'public/pages#home'
  get 'dashboard', to: 'public/pages#dashboard', as: :dashboard

  resources :reviews, only: %i[index create], controller: 'public/reviews' do
    member do
      patch :increment_views
      patch :toggle_visibility
      patch :update_priority
    end
  end

  get '/landing', to: 'public/landing_pages#show', as: :landing

  resources :faqs, only: %i[index new create edit update destroy], controller: 'public/faqs' do
    member do
      post :increment_click
      patch :toggle_visibility
    end
  end

  resource :interests, only: %i[new create], controller: 'public/interests'

  # Analytics routes
  resources :feature_events, only: [:create], controller: 'analytics/feature_events'
  resource :share, only: [:create], controller: 'analytics/feature_events'
  post 'pricing_interest/:plan',
       to: 'analytics/pricing_interests#track',
       as: :pricing_interest

  # Dashboards
  namespace :dashboard do
    resource :admin, only: [:show], controller: 'admin/admin' do
      get 'journey/:id', to: 'admin/admin#journey', as: :journey
      get :export_registrations, defaults: { format: :csv }
    end

    namespace :admin do
      resources :users, only: %i[new create edit update destroy] do
        member do
          patch :ban
        end
      end
    end

    resource :manager, only: [:show], controller: 'manager/manager'

    resource :customer, only: [:show], controller: 'customer/customer' do
      get :plans
      get :checkout
      delete :cancel, to: 'customer/customer#cancel'
      post :checkout
      patch :dismiss_reset
      patch :dismiss_tutorial
    end

    namespace :customer do
      resources :charters, only: %i[new create show edit update destroy] do
        resources :goals, only: [:update], module: :charters
        get :new_reset, on: :collection
        post :create_reset, on: :collection
        post :skip_reset, on: :collection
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
        resource :charter, only: %i[new create show edit update destroy],
                           module: :groups, as: :group_charter do
          patch 'goals/:goal_id/focus', to: 'charters#focus_goal', as: :focus_goal
        end
      end

      resources :check_ins, only: %i[create index] do
        member do
          patch :flag
          post :report
          patch :clear_reports
        end
      end

      resources :reset_charters, only: %i[index show] do
        member do
          get :check_ins
        end
      end
    end

    resource :billing, only: [:show], controller: 'billing'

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
  end
end
