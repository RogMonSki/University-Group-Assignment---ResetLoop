# frozen_string_literal: true

module Dashboard
  # Handles the customer dashboard view.
  class CustomerController < ApplicationController
    before_action :authenticate_user!

    def show
      authorize! :show, :customer_dashboard
      @solo_charter = current_user.solo_charter
      @has_group_charters = current_user.has_group_charters?
    end
  end
end
