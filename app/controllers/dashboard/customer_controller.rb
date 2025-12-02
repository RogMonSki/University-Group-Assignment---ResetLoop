# frozen_string_literal: true

module Dashboard
  class CustomerController < ApplicationController
    before_action :authenticate_user!

    def show
      authorize! :show, :customer_dashboard
      # Placeholder for future customer dashboard features
    end
  end
end
