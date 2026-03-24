# frozen_string_literal: true

module Dashboard
  # Handles the manager dashboard with analytics and reporting.
  class ManagerController < ApplicationController
    before_action :authenticate_user!

    def show
      authorize! :show, :manager_dashboard
      @feature_interests = feature_interest_stats
      @feature_shares = feature_share_stats
      @page_visits = PageVisit.analytics
      @interests = Interest.order(created_at: :desc)

      load_landing_geo_stats
      load_pricing_stats
      load_registration_stats
      load_subscription_stats
      load_check_in_stats
    end

    private

    def feature_interest_stats
      FeatureEvent
        .where(event_type: 'hover')
        .group(:feature_name)
        .select('feature_name, COUNT(*) AS hover_count, AVG(duration) AS avg_hover_duration')
    end

    def feature_share_stats
      FeatureEvent
        .where(event_type: 'share')
        .group(:feature_name, :platform)
        .select('feature_name, platform, COUNT(*) AS share_count')
        .to_a
    end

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
      @pricing_clicks_today = PricingInterest.where(created_at: Time.zone.now.beginning_of_day..).count
    end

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

    def load_subscription_stats
      set_subscription_date_range
      range = subscription_range

      @subscription_counts = subscription_counts_for(range)
      @total_users = @subscription_counts.values.sum
      @active_counts = active_counts_for(range)
    end

    def set_subscription_date_range
      @date_parse_error = false
      @start_date = parse_date_param(:start_date, Time.zone.now.beginning_of_month.to_date)
      @end_date = parse_date_param(:end_date, Time.zone.now.end_of_month.to_date)

      flash.now[:alert] = 'Incorrect date added. Showing default range.' if @date_parse_error
      normalize_subscription_range
    end

    def normalize_subscription_range
      @start_date, @end_date = @end_date, @start_date if @start_date > @end_date
    end

    def subscription_range
      @start_date.beginning_of_day..@end_date.end_of_day
    end

    def subscription_counts_for(range)
      UserSubscriptions.group(:plan_name).where(started_at: range).count
    end

    def active_counts_for(range)
      UserSubscriptions.where(active: true, started_at: range).group(:plan_name).count
    end

    def parse_date_param(key, fallback)
      value = params[key]
      return fallback if value.blank?

      Date.parse(value)
    rescue ArgumentError, TypeError
      @date_parse_error = true
      fallback
    end

    def load_check_in_stats
      @check_in_totals = CheckIn.group(:check_in_type).count
      @check_in_total = CheckIn.count
      @check_ins_this_week = CheckIn.this_week.group(:check_in_type).count
      @check_ins_this_week_total = CheckIn.this_week.count
      @check_ins_this_month = CheckIn.this_month.group(:check_in_type).count
      @check_ins_this_month_total = CheckIn.this_month.count
    end
  end
end
