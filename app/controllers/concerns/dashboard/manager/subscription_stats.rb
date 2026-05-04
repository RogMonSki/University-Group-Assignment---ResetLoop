# frozen_string_literal: true

module Dashboard
  module Manager
    # Provides subscription analytics methods for the manager dashboard.
    module SubscriptionStats
      extend ActiveSupport::Concern

      private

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
    end
  end
end
