class RegistrationReportsController < ApplicationController
  # Protect this in your app as appropriate, e.g.:
  # before_action :authenticate_user!
  # before_action :require_admin!

  def registrations_by_location
    # Returns an array of [country, city, registrations_count]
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
end
