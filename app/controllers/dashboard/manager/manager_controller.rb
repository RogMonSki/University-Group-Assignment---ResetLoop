# frozen_string_literal: true

module Dashboard
  module Manager
    # Handles the manager dashboard with analytics and reporting.
    class ManagerController < ApplicationController
      def self.local_prefixes
        super + ['dashboard/manager']
      end

      include SubscriptionStats
      include RegistrationStats

      before_action :authenticate_user!

      def show
        authorize! :show, :manager_dashboard
        load_event_stats
        load_landing_geo_stats
        load_pricing_stats
        load_registration_stats
        load_subscription_stats
        load_group_stats
        load_check_in_stats
        load_charter_stats
      end

      private

      def load_event_stats
        @feature_interests = feature_interest_stats
        @feature_shares = feature_share_stats
        @page_visits = Analytics::PageVisit.analytics
        @interests = Content::Interest.order(created_at: :desc)
      end

      def feature_interest_stats
        Analytics::FeatureEvent
          .where(event_type: 'hover')
          .group(:feature_name)
          .select('feature_name, COUNT(*) AS hover_count, AVG(duration) AS avg_hover_duration')
      end

      def feature_share_stats
        Analytics::FeatureEvent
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
        @pricing_counts = Analytics::PricingInterest.group(:plan).count
        @total_pricing_clicks = @pricing_counts.values.sum
        @pricing_clicks_today = Analytics::PricingInterest.where(created_at: Time.zone.now.beginning_of_day..).count
      end

      def load_check_in_stats
        @check_in_totals = CheckIn.group(:check_in_type).count
        @check_in_total = CheckIn.count
        @check_ins_this_week = CheckIn.this_week.group(:check_in_type).count
        @check_ins_this_week_total = CheckIn.this_week.count
        @check_ins_this_month = CheckIn.this_month.group(:check_in_type).count
        @check_ins_this_month_total = CheckIn.this_month.count
        @active_customers_count = User.active_customers.count
      end

      def load_group_stats
        @total_groups = Core::Group.count
        @avg_group_size = Core::Group.average(:user_count)&.round(1) || 0.0
        @unique_group_owners = Core::Group.select(:owner_id).distinct.count

        @groups_by_week = Core::Group.group_by_week(:created_at).count
        @groups_by_month = Core::Group.group_by_month(:created_at).count

        @groups_by_size = group_size_distribution
      end

      def group_size_distribution
        {
          solo: Core::Group.where(user_count: 1).count,
          small: Core::Group.where(user_count: 2..5).count,
          medium: Core::Group.where(user_count: 6..10).count,
          large: Core::Group.where('user_count > ?', 10).count
        }
      end

      def load_charter_stats
        @total_charters = Charter.count

        # Utilizing the groupdate gem for easy timeframe aggregations
        @charters_by_week = Charter.group_by_week(:created_at).count
        @charters_by_month = Charter.group_by_month(:created_at).count
      end
    end
  end
end
