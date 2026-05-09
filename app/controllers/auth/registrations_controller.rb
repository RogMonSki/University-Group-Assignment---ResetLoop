# frozen_string_literal: true

# Custom Devise registration controller that links new users to Ahoy visits.
module Auth
  # Custom Devise registration controller that links new users to Ahoy visits.
  class RegistrationsController < Devise::RegistrationsController
    before_action :configure_sign_up_params, only: [:create]
    before_action :configure_account_update_params, only: [:update]

    def create
      super do |resource|
        if resource.persisted?
          visit = try(:current_visit)

          resource.update(ahoy_visit_id: visit.id) if visit.present?

          ahoy.track('user_registration')
        end
      end
    end

    def update
      super
    end

    protected

    def configure_sign_up_params
      devise_parameter_sanitizer.permit(:sign_up, keys: [:name])
    end

    def configure_account_update_params
      devise_parameter_sanitizer.permit(:account_update, keys: [:name])
    end
  end
end
