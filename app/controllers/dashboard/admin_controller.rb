# frozen_string_literal: true

module Dashboard
  class AdminController < ApplicationController
    before_action :authenticate_user!

    def show
      authorize! :show, :admin_dashboard
      @users = User.all
      # TODO: Load registrations when model is implemented
      # @registrations = Registration.all
      @pending_faqs = Faq.where(visible: false).order(:id)
      @visible_faqs = Faq.where(visible: true).order(:id)
      # @questions = Question.all
      # TODO: Load reviews when model is implemented
      # @reviews = Review.all
    end
  end
end
