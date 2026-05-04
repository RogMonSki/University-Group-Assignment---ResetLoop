# frozen_string_literal: true

# Tracks pricing plan interest clicks for analytics.
module Analytics
  # Tracks pricing plan interest clicks for analytics.
  class PricingInterestsController < ApplicationController
    def track
      authorize! :create, Analytics::PricingInterest
      plan = params[:plan].to_s.downcase
      Analytics::PricingInterest.create!(
        plan: plan,
        ip_address: request.remote_ip,
        user_agent: request.user_agent
      )

      redirect_to root_path(anchor: 'pricing')
    rescue ActiveRecord::RecordInvalid
      redirect_to root_path(anchor: 'pricing')
    end
  end
end
