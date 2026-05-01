# frozen_string_literal: true

# Records feature interaction events (hovers, shares) for analytics.
module Analytics
  class FeatureEventsController < ApplicationController
    skip_before_action :verify_authenticity_token

    def create
      Analytics::FeatureEvent.create!(
        feature_name: params[:feature_name],
        event_type: params[:event_type],
        duration: params[:duration],
        platform: params[:platform]
      )
      head :ok
    end
  end
end
