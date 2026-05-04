# frozen_string_literal: true

module Dashboard
  module Manager
    # Provides registration geo-analytics methods for the manager dashboard.
    module RegistrationStats
      extend ActiveSupport::Concern

      private

      def load_registration_stats
        @registration_stats = User
                              .left_joins(:ahoy_visit)
                              .group(country_coalesce, city_coalesce)
                              .order(Arel.sql(registration_order_sql))
                              .limit(15)
                              .pluck(Arel.sql(country_coalesce), Arel.sql(city_coalesce), Arel.sql('COUNT(users.id)'))
      end

      def country_coalesce
        "COALESCE(ahoy_visits.country, 'Unknown')"
      end

      def city_coalesce
        "COALESCE(ahoy_visits.city, 'Unknown')"
      end

      def registration_order_sql
        "COUNT(users.id) DESC, #{country_coalesce} ASC, #{city_coalesce} ASC"
      end
    end
  end
end
