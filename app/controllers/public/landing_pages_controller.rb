# frozen_string_literal: true

# Serves the landing page and tracks page views via Ahoy.
module Public
  class LandingPagesController < ApplicationController
    def show
      ahoy.track 'Landing Page View', page: '/'
    end
  end
end
