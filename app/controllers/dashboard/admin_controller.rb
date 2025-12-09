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
      @interests = Interest.all.order(created_at: :desc)
    end

    def journey
      @interest = Interest.find(params[:id])
      @page_visits = PageVisit.where(ip_address: @interest.ip_address).order(:created_at)
    end
    private
    # Check Admin Access
    def authorize_admin!
      unless current_user.admin?
        reidrect_to dashboard_customer_path alret: "Cannot access"
      end
    end
  end
end
