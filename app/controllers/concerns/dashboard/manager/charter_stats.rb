# frozen_string_literal: true

module Dashboard
  module Manager
    # Provides charter analytics methods for the manager dashboard.
    module CharterStats
      extend ActiveSupport::Concern
      include DateRangeFilterable

      private

      def load_charter_stats
        set_charter_date_range
        range = charter_range

        @total_charters = Charter.where(created_at: range).count
        @charters_by_week = Charter.where(created_at: range).group_by_week(:created_at).count
        @charters_by_month = Charter.where(created_at: range).group_by_month(:created_at).count
      end

      def set_charter_date_range
        @date_parse_error = false
        default_start = Charter.minimum(:created_at)&.to_date || Time.zone.today
        default_end = Time.zone.today

        @charter_start_date = parse_date_param(:charter_start_date, default_start)
        @charter_end_date = parse_date_param(:charter_end_date, default_end)

        if @date_parse_error
          flash.now[:alert] = 'Incorrect charter date added. Showing default range.'
        end

        @charter_start_date, @charter_end_date =
          normalize_date_range(@charter_start_date, @charter_end_date)
      end

      def charter_range
        @charter_start_date.beginning_of_day..@charter_end_date.end_of_day
      end
    end
  end
end
