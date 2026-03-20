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
      return redirect_back(fallback_location: dashboard_customer_contact_sales_path) if plan == 'enterprise'

      return unless request.post?

      unless allowed_plan?(plan)
        return redirect_to(plans_dashboard_customer_path, alert: 'Invalid plan selected.')
      end

      update_subscription!(plan)
      redirect_to(dashboard_customer_path, notice: 'Plan updated successfully.')
    end

    private

    def allowed_plan?(plan)
      %w[free professional].include?(plan)
    end

    def update_subscription!(plan)
      current_user.user_subscriptions.update!(
        plan_name: plan,
        active: true,
        started_at: Time.current
      )
    end
  end
end
