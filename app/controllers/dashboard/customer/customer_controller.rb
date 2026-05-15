# frozen_string_literal: true

module Dashboard
  module Customer
    # Handles the customer dashboard view.
    class CustomerController < ApplicationController
      def self.local_prefixes
        super + ['dashboard/customer']
      end

      before_action :authenticate_user!
      before_action :purge_expired_check_ins!, only: :show

      def show
        authorize! :show, :customer_dashboard
        load_dashboard_data
        load_tutorial_data
      end

      def dismiss_deletions
        current_user.check_ins.where(flagged_for_deletion: true).destroy_all
        redirect_to dashboard_customer_path
      end

      def dismiss_reset
        current_user.update!(reset_flag: false)
        redirect_to dashboard_customer_path
      end

      def dismiss_tutorial
        current_user.update!(tutorial_seen: true)
        redirect_to dashboard_customer_path
      end

      def plans
        authorize! :show, :plans
      end

      def checkout
        authorize! :show, :checkout

        plan = params.expect(:plan).to_s
        return unless request.post?

        return redirect_to(plans_dashboard_customer_path, alert: 'Invalid plan selected.') unless allowed_plan?(plan)

        # do some verification here to confirm the user has paid
        # this would be done through a third party payment gateway - stripe

        update_subscription!(plan, true)
        redirect_to(dashboard_customer_path, notice: 'Plan updated successfully.')
      end

      def cancel
        authorize! :show, :cancel
        return unless cancellation_allowed?

        # make API call to payment gateway to cancel the subscription - this would be done through the stripe API
        update_subscription!('free', false)
        redirect_to(dashboard_customer_path, notice: 'Plan cancelled successfully.')
      end

      private

      def load_dashboard_data
        @active_charter = current_user.active_charter
        @user_groups = current_user.all_groups
        load_check_ins
        load_reset_celebration_data
        load_progress_stats
      end

      def load_check_ins
        load_check_in_data
        load_reset_popup_data
      end

      def load_check_in_data
        @check_ins = current_user.visible_check_ins
                                 .visible_in_feed
                                 .order(created_at: :desc)
                                 .limit(20)
        @total_check_ins = current_user.visible_check_ins.visible_in_feed.count
        @flagged_check_ins = current_user.check_ins.where(flagged_for_deletion: true)
      end

      def load_progress_stats
        @checked_in_today = current_user.checked_in_today?
        @current_streak = current_user.current_streak
        @longest_streak = current_user.longest_streak
        @check_ins_this_week = current_user.check_ins_this_week
        @goals_completed_this_week = current_user.goals_completed_this_week
        @completion_rate = current_user.overall_completion_rate
      end

      def load_reset_popup_data
        @reset_popup_visible = current_user.reset_popup_visible?
        @progressive_check_ins = @reset_popup_visible ? CheckIn.progressive_for_user(current_user, limit: 5) : []
      end

      def load_tutorial_data
        @tutorial_visible = current_user.tutorial_popup_visible?
      end

      def load_reset_celebration_data
        completed_charter_id = flash[:reset_completed_charter_id]
        return unless completed_charter_id

        charter = current_user.completed_reset_charters.find_by(id: completed_charter_id)
        return unless charter

        @reset_celebration_visible = true
        @completed_reset_charter = charter
        @reset_celebration_check_ins = CheckIn.for_charter(charter, user: current_user).limit(10)
      end

      def purge_expired_check_ins!
        current_user.purge_expired_check_ins
      end

      def cancellation_allowed?
        if current_user.user_subscriptions.blank?
          redirect_to(dashboard_customer_path, alert: 'No active subscription found.')
          return false
        end

        if current_user.user_subscriptions.free?
          redirect_to(dashboard_customer_path, alert: 'The free plan cannot be cancelled.')
          return false
        end

        true
      end

      def allowed_plan?(plan)
        %w[free professional enterprise].include?(plan)
      end

      def update_subscription!(plan, active)
        current_user.user_subscriptions.update!(
          plan_name: plan,
          active: active,
          started_at: Time.current,
          expires_at: plan == 'free' ? 1.year.from_now : 1.month.from_now
        )
      end
    end
  end
end
