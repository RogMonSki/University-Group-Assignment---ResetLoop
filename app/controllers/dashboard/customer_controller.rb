# frozen_string_literal: true

module Dashboard
  # Handles the customer dashboard view.
  class CustomerController < ApplicationController
    before_action :authenticate_user!

    def show
      authorize! :show, :customer_dashboard
      @check_ins = current_user.check_ins.order(created_at: :desc).limit(20)
    end
    def update_reminders
      if current_user.update(reminder_params)
        redirect_to dashboard_customer_path, notice: 'Your Reminder settings updated successfully!'
      else
        @check_ins = current_user.check_ins.order(created_at: :desc).limit(20)
        redirect_to dashboard_customer_path, notice: 'Failed to updated your settings'
      end
    end

    private

    def reminder_params
      params.require(:user).permit(:reminder_enabled, :reminder_time, :reminder_frequency, reminder_days: [])
    end
  end
end
