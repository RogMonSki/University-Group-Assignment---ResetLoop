# frozen_string_literal: true

module Dashboard
  # Handles the customer dashboard view.
  class CustomerController < ApplicationController
    before_action :authenticate_user!

    def show
      authorize! :show, :customer_dashboard
      # Placeholder for future customer dashboard features
    end

    def plans
      authorize! :show, :plans
    end

    def checkout
      authorize! :show, :checkout

      plan = params[:plan].to_s
      return unless request.post?

      unless allowed_plan?(plan)
        return redirect_to(plans_dashboard_customer_path, alert: 'Invalid plan selected.')
      end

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
