# frozen_string_literal: true

# Handles user interest registration and listing.
module Public
  # Handles user interest registration and listing.
  class InterestsController < ApplicationController
    before_action :authenticate_user!, only: :index
    def index
      @monthly_interests = Content::Interest.group_by_month(:created_at, format: '%Y-%m').count

      @labels = @monthly_interests.keys
      @data = @monthly_interests.values
    end

    def new
      @interest = Content::Interest.new
    end

    def create
      @interest = Content::Interest.new(interest_params)
      @interest.ip_address = request.remote_ip

      if @interest.save
        # Success -> to dashboard
        redirect_to dashboard_path, notice: 'Successfully registered interest. Thank you!'
      else
        # Failed
        redirect_to new_interests_path, alert: 'Failed to register interest.'
      end
    end

    private

    def interest_params
      # Using username, email, phone, details
      params.expect(interest: %i[username email phone details])
    end
  end
end
