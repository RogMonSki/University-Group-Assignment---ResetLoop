module Users
  class RegistrationsController < Devise::RegistrationsController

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
  end
end
