# frozen_string_literal: true

# Records feature interaction events (hovers, shares) for analytics.
module Analytics
  # Records feature interaction events (hovers, shares) for analytics.
  class FeatureEventsController < ApplicationController
    skip_before_action :verify_authenticity_token

    def create
      authorize! :create, Analytics::FeatureEvent
      Analytics::FeatureEvent.create!(feature_event_params)
      head :ok
    rescue ActiveRecord::RecordInvalid
      head :unprocessable_content
    end

    private

    def feature_event_params
      params.permit(:feature_name, :event_type, :duration, :platform)
    end
  end
end
