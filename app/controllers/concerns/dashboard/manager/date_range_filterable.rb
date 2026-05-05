# frozen_string_literal: true

module Dashboard
  module Manager
    # Shared date-range parsing and normalization for dashboard stats concerns.
    module DateRangeFilterable
      private

      def parse_date_param(key, fallback)
        value = params[key]
        return fallback if value.blank?

        Date.parse(value)
      rescue ArgumentError, TypeError
        @date_parse_error = true
        fallback
      end

      def normalize_date_range(start_date, end_date)
        start_date, end_date = end_date, start_date if start_date > end_date
        [start_date, end_date]
      end
    end
  end
end
