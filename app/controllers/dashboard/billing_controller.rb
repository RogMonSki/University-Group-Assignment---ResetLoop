# frozen_string_literal: true

module Dashboard
  # Displays billing and subscription information for the current user.
  class BillingController < ApplicationController
    before_action :authenticate_user!

    def show
      authorize! :show, :billing
    end
  end
end
