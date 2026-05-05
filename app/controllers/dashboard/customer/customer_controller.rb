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
        @solo_charter = current_user.solo_charter
        @user_groups = current_user.all_groups
        @check_ins = current_user.check_ins.where(flagged_for_deletion: false).order(created_at: :desc).limit(20)
        @total_check_ins = current_user.check_ins.where(flagged_for_deletion: false).count
        @flagged_check_ins = current_user.check_ins.where(flagged_for_deletion: true)
      end

      def dismiss_deletions
        current_user.check_ins.where(flagged_for_deletion: true).destroy_all
        redirect_to dashboard_customer_path
      end

      def update_reminders
        if current_user.update(reminder_params)
          redirect_to dashboard_customer_path, notice: 'Your Reminder settings updated successfully!'
        else
          @check_ins = current_user.check_ins.order(created_at: :desc).limit(20)
          redirect_to dashboard_customer_path, notice: 'Failed to update your settings'
        end
      end

      def plans
        authorize! :show, :plans
      end

      def checkout
        authorize! :show, :checkout

        plan = params[:plan].to_s
        return unless request.post?

        return redirect_to(plans_dashboard_customer_path, alert: 'Invalid plan selected.') unless allowed_plan?(plan)

        # do some verification here to confirm the user has paid
        # this would be done through a third party payment gateway - stripe

        update_subscription!(plan, true)
        redirect_to(dashboard_customer_path, notice: 'Plan updated successfully.')
      end

      def cancel
        authorize! :show, :cancel

        # make API call to payment gateway to cancel the subscription - this would be done through the stripe API
        update_subscription!('free', false)
        redirect_to(dashboard_customer_path, notice: 'Plan cancelled successfully.')
      end

      private

      def purge_expired_check_ins!
        current_user.purge_expired_check_ins
      end

      def reminder_params
        params.expect(user: [:reminder_enabled, :reminder_time, :reminder_frequency, { reminder_days: [] }])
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
