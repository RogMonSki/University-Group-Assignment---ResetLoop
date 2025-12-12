# frozen_string_literal: true

class RegistrationsController < Devise::RegistrationsController
  def create
    super do |resource|
      if resource.persisted?
        visit = try(:current_visit)

        resource.update_column(:ahoy_visit_id, visit.id) if visit.present?

        ahoy.track('user_registration')
      end
    end
  end
end
# end
