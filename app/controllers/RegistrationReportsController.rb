class RegistrationReportsController < ApplicationController
  before_action :authenticate_user!, only: [:registrations_by_location]
  before_action :require_manager,    only: [:registrations_by_location]
  
  def registrations_by_location
    @registration_stats =
      User.left_joins(:ahoy_visit)
          .group(
            "COALESCE(ahoy_visits.country, 'Unknown')",
            "COALESCE(ahoy_visits.city, 'Unknown')"
          )
          .order(
            Arel.sql(
              "COUNT(users.id) DESC, " \
              "COALESCE(ahoy_visits.country, 'Unknown') ASC, " \
              "COALESCE(ahoy_visits.city, 'Unknown') ASC"
            )
          )
          .pluck(
            Arel.sql("COALESCE(ahoy_visits.country, 'Unknown') AS country"),
            Arel.sql("COALESCE(ahoy_visits.city, 'Unknown') AS city"),
            Arel.sql("COUNT(users.id) AS registrations_count")
          )
  end

  def require_manager
    unless current_user&.manager?
      redirect_to root_path, alert: 'Access denied.'
    end
  end
end
