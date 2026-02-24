# frozen_string_literal: true

# Tracks pricing plan interest clicks for analytics.
class PricingInterestsController < ApplicationController
  # before_action :authenticate_user!, only: [:report]
  # before_action :require_admin, only: [:report]

  def track
    plan = params[:plan].to_s.downcase

    if PricingInterest::PLANS.include?(plan)
      PricingInterest.create(
        plan: plan,
        ip_address: request.remote_ip,
        user_agent: request.user_agent
      )
    end

    # will need to change
    redirect_to root_path(anchor: 'pricing')
  end

  # def report
  #   @counts = PricingInterest.group(:plan).count

  #   @daily_counts = PricingInterest
  #       .group(:plan)
  #       .group("created_at::date")
  #       .order("created_at::date")
  #       .count
  # end

  # def require_admin
  #   unless current_user&.admin?
  #     redirect_to root_path, alert: 'Access denied.'
  #   end
  # end
end
