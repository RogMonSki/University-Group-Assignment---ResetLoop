# frozen_string_literal: true

# Tracks pricing plan interest clicks for analytics.
module Analytics
  # Tracks pricing plan interest clicks for analytics.
  class PricingInterestsController < ApplicationController
    def track
      authorize! :create, Analytics::PricingInterest
      plan = params.expect(:plan).to_s.downcase
      Analytics::PricingInterest.create!(
        plan: plan,
        ip_address: request.remote_ip,
        user_agent: request.user_agent
      )

      redirect_to new_user_session_path
    rescue ActiveRecord::RecordInvalid
      redirect_to new_user_session_path, alert: 'Something went wrong. Please try again.'
    end
  end
end
