# frozen_string_literal: true

module Dashboard
  # Handles the admin dashboard view and interest journey tracking.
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
      @reviews = Review.where(priority: 0).order(created_at: :desc)
      @featured_reviews = Review.where.not(priority: 0).order(priority: :asc)

      @interests = Interest.order(created_at: :desc)
      # @personal_charters = Group.solo_charters.includes(:owner).order(created_at: :desc)
      @personal_charters = Group.where(user_count: 1)

      load_check_ins
    end

    def journey
      @interest = Interest.find(params[:id])
      @page_visits = PageVisit.where(ip_address: @interest.ip_address).order(:created_at)
    end

    private

    def load_check_ins
      @check_in_date = params[:date].present? ? Date.parse(params[:date]) : Date.current
      @check_ins = CheckIn.includes(:user).where(created_at: @check_in_date.all_day).order(created_at: :desc)
    rescue ArgumentError
      @check_in_date = Date.current
      @check_ins = CheckIn.includes(:user).where(created_at: @check_in_date.all_day).order(created_at: :desc)
    end
  end
end
