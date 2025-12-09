# frozen_string_literal: true

module Dashboard
  class ManagerController < ApplicationController
    before_action :authenticate_user!

    def show
      authorize! :show, :manager_dashboard
      # TODO: Load metrics data when analytics are implemented
      # @page_visits = PageVisit.analytics
      # @feature_interests = FeatureInterest.analytics
      # @feature_shares = FeatureShare.analytics
      # @pricing_interests = PricingInterest.analytics
      @page_visits = PageVisit.analytics
      @interests = Interest.all.order(created_at: :desc)
    end
  end
end
