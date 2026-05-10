# frozen_string_literal: true

module Dashboard
  module Manager
    # Provides check-in analytics methods for the manager dashboard.
    module CheckInStats
      extend ActiveSupport::Concern
      include DateRangeFilterable

      private

      def load_check_in_stats
        set_check_in_date_range
        load_check_in_counts
        load_active_customer_stats
        load_check_ins_over_time
        load_group_check_in_stats
      end

      def load_check_in_counts
        range = check_in_range
        @check_in_totals = CheckIn.where(created_at: range).group(:check_in_type).count
        @check_in_total = @check_in_totals.values.sum
        load_timeframe_check_in_counts
      end

      def load_timeframe_check_in_counts
        @check_ins_this_week = CheckIn.this_week.group(:check_in_type).count
        @check_ins_this_week_total = CheckIn.this_week.count
        @check_ins_this_month = CheckIn.this_month.group(:check_in_type).count
        @check_ins_this_month_total = CheckIn.this_month.count
      end

      def load_active_customer_stats
        range = check_in_range
        @active_customers_count = User.active_customers.count
        @active_customers_in_range = User.customer.joins(:check_ins)
                                         .where(check_ins: { created_at: range })
                                         .distinct.count
        @avg_check_ins_per_user = safe_average(@check_in_total, @active_customers_in_range)
        @avg_check_ins_per_user_by_type = @check_in_totals.transform_values do |count|
          safe_average(count, @active_customers_in_range)
        end
      end

      def load_check_ins_over_time
        range = check_in_range
        @check_ins_over_time = CheckIn.where(created_at: range).group_by_day(:created_at).count
        days_in_range = [(range.end.to_date - range.begin.to_date).to_i + 1, 1].max
        @avg_check_ins_per_day = safe_average(@check_in_total, days_in_range)
      end

      def load_group_check_in_stats
        @check_ins_per_group_counts = check_ins_per_group_counts(flagged: false)
        @flagged_check_ins_per_group_counts = check_ins_per_group_counts(flagged: true)
        @total_check_ins_per_group = @check_ins_per_group_counts.values.sum
        @total_flagged_check_ins_per_group = @flagged_check_ins_per_group_counts.values.sum
        @avg_check_ins_per_group = average_of_group_counts(@check_ins_per_group_counts)
        @avg_flagged_check_ins_per_group = average_of_group_counts(@flagged_check_ins_per_group_counts)
      end

      def check_ins_per_group_counts(flagged:)
        Core::Group
          .left_joins(members: :check_ins)
          .where(check_ins: { flagged_for_deletion: flagged })
          .group('groups.id')
          .count('check_ins.id')
      end

      def average_of_group_counts(counts)
        return 0.0 if counts.empty?

        (counts.values.sum.to_f / counts.size).round(1)
      end

      def set_check_in_date_range
        @date_parse_error = false
        default_start = 30.days.ago.to_date
        default_end = Time.zone.today

        @check_in_start_date = parse_date_param(:check_in_start_date, default_start)
        @check_in_end_date = parse_date_param(:check_in_end_date, default_end)

        flash.now[:alert] = 'Incorrect check-in date added. Showing default range.' if @date_parse_error

        @check_in_start_date, @check_in_end_date =
          normalize_date_range(@check_in_start_date, @check_in_end_date)
      end

      def check_in_range
        @check_in_start_date.beginning_of_day..@check_in_end_date.end_of_day
      end

      def safe_average(numerator, denominator)
        return 0.0 if denominator.zero?

        (numerator.to_f / denominator).round(1)
      end
    end
  end
end
