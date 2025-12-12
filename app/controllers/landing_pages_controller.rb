# frozen_string_literal: true

class LandingPagesController < ApplicationController
  def show
    ahoy.track 'Landing Page View', page: '/'
  end
end
