module Users
  class RegistrationsController < Devise::RegistrationsController
    before_action :authenticate_user!, only: [:landing_geo]
    before_action :require_manager,    only: [:landing_geo]

    def create
      super do |resource|
        if resource.persisted?
          visit = try(:current_visit)

          if visit.present?
            resource.update_column(:ahoy_visit_id, visit.id)
          end

          ahoy.track("user_registration")
        end
      end
    end

    private

    def require_manager
      unless current_user&.manager?
        redirect_to root_path, alert: 'Access denied.'
      end
    end
  end
end
