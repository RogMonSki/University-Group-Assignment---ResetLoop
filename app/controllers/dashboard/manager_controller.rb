# frozen_string_literal: true

module Dashboard
  class ManagerController < ApplicationController
    before_action :authenticate_user!

    def show
      authorize! :show, :manager_dashboard
      # TODO: Load metrics data when analytics are implemented
      # @page_visits = PageVisit.analytics
      # @registrations = Registration.analytics
      @feature_interests = FeatureEvent
                           .where(event_type: 'hover')
                           .group(:feature_name)
                           .select(
                             'feature_name, COUNT(*) AS hover_count, AVG(duration) AS avg_hover_duration'
                           )
      @feature_shares = FeatureEvent
                        .where(event_type: 'share')
                        .group(:feature_name, :platform)
                        .select('feature_name, platform, COUNT(*) AS share_count')
                        .to_a
      # @pricing_interests = PricingInterest.analytics
      @page_visits = PageVisit.analytics
      @interests = Interest.all.order(created_at: :desc)

      load_landing_geo_stats
      load_pricing_stats
      load_registration_stats
    end

    private

    def load_landing_geo_stats
      landing_event_name = 'Landing Page View'

      @landing_geo_stats = Ahoy::Visit
                           .joins(:events)
                           .where(ahoy_events: { name: landing_event_name })
                           .group(:country, :region, :city)
                           .order(Arel.sql('count_all DESC'))
                           .limit(20)
                           .count
    end

    def load_pricing_stats
      @pricing_counts = PricingInterest.group(:plan).count
      @total_pricing_clicks = @pricing_counts.values.sum
      @pricing_clicks_today = PricingInterest.where('created_at >= ?', Time.zone.now.beginning_of_day).count
    end

    def load_registration_stats
      @registration_stats = User
                            .left_joins(:ahoy_visit)
                            .group(
                              "COALESCE(ahoy_visits.country, 'Unknown')",
                              "COALESCE(ahoy_visits.city, 'Unknown')"
                            )
                            .order(
                              Arel.sql(
                                'COUNT(users.id) DESC, ' \
                                "COALESCE(ahoy_visits.country, 'Unknown') ASC, " \
                                "COALESCE(ahoy_visits.city, 'Unknown') ASC"
                              )
                            )
                            .limit(15)
                            .pluck(
                              Arel.sql("COALESCE(ahoy_visits.country, 'Unknown')"),
                              Arel.sql("COALESCE(ahoy_visits.city, 'Unknown')"),
                              Arel.sql('COUNT(users.id)')
                            )
    end
  end
end
