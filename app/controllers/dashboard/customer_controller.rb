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

      # render a contact sales page if plan selected is enterprise
      if params[:plan] == 'enterprise'
        redirect_back dashboard_customer_contact_sales_path
      end

      # otherwise, render a checkout page for the specific plan
    end

  end
end
