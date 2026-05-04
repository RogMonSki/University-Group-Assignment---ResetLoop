# frozen_string_literal: true

# Custom Devise registration controller that links new users to Ahoy visits.
module Auth
  # Custom Devise registration controller that links new users to Ahoy visits.
  class RegistrationsController < Devise::RegistrationsController
    def create
      super do |resource|
        if resource.persisted?
          visit = try(:current_visit)

          resource.update(ahoy_visit_id: visit.id) if visit.present?

          ahoy.track('user_registration')
        end
      end
    end
  end
end
