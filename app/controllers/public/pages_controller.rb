# frozen_string_literal: true

# Serves static pages including the home page and handles interest submissions.
module Public
  # Serves static pages including the home page and handles interest submissions.
  class PagesController < ApplicationController
    # layout 'landing', only: [:home]
    before_action :register_page_visit, only: [:home]

    def home
      @faqs = Content::Faq.where(visible: true).order(:id)
      @faq = Content::Faq.new
      ahoy.track 'Landing Page View'

      @featured_reviews = Content::Review.where(visibility: true).where.not(priority: 0).order(:priority)[0..2]

      # load the first 5 reviews for the reviews controller
      @limit = 5
      @reviews = Content::Review.where(visibility: true).order(priority: :asc).limit(@limit)
      @next_offset = @limit
      @has_more = Content::Review.count > @limit
    end

    def dashboard
      authenticate_user! # Have to login
      redirect_to dashboard_path_for(current_user)
    end

    private

    def register_page_visit
      Analytics::PageVisit.create(
        user: current_user,
        page_url: request.path,
        ip_address: request.remote_ip
      )
    rescue StandardError
      nil
    end

    def dashboard_path_for(user)
      return dashboard_admin_path if user.admin?
      return dashboard_manager_path if user.manager?

      dashboard_customer_path
    end
  end
end
