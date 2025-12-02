# frozen_string_literal: true

module Dashboard
  class AdminController < ApplicationController
    before_action :authenticate_user!

    def show
      authorize! :show, :admin_dashboard
      @users = User.all
      # TODO: Load registrations when model is implemented
      # @registrations = Registration.all
      # TODO: Load questions when model is implemented
      # @questions = Question.all
      # TODO: Load reviews when model is implemented
      # @reviews = Review.all
    end
  end
end
