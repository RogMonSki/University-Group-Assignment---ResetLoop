# frozen_string_literal: true

module Dashboard
  class ManagerController < ApplicationController
    before_action :authenticate_user!

    def show
      authorize! :show, :manager_dashboard
      # TODO: Load metrics data when analytics are implemented
      # @page_visits = PageVisit.analytics
      # @registrations = Registration.analytics
      @feature_interests = FeatureEvent
                     .where(event_type: "hover")
                     .group(:feature_name)
                     .select(
                       "feature_name, COUNT(*) AS hover_count, AVG(duration) AS avg_hover_duration"
                     )
      @feature_shares = FeatureEvent
                      .where(event_type: "share")
                      .group(:feature_name, :platform)
                      .select("feature_name, platform, COUNT(*) AS share_count")
                      .to_a
      # @pricing_interests = PricingInterest.analytics
      @page_visits = PageVisit.analytics
      @interests = Interest.all.order(created_at: :desc)
    end
  end
end




