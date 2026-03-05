# frozen_string_literal: true

module Dashboard
  # Handles the customer dashboard view.
  class CustomerController < ApplicationController
    before_action :authenticate_user!

    def show
      authorize! :show, :customer_dashboard
      @check_ins = current_user.check_ins.order(created_at: :desc).limit(20)
    end
  end
end
