# frozen_string_literal: true

# Serves static pages including the home page and handles interest submissions.
module Public
  # Serves static pages including the home page and handles interest submissions.
  class PagesController < ApplicationController
    # layout 'landing', only: [:home]
    before_action :register_page_visit, only: [:home]

    REVIEW_PAGE_SIZE = 5
    FAQ_PAGE_SIZE = 5

    def home
      @faq = Content::Faq.new
      ahoy.track 'Landing Page View'

      load_featured_reviews
      load_reviews
      load_faqs
    end

    def dashboard
      authenticate_user! # Have to login
      redirect_to dashboard_path_for(current_user)
    end

    private

    def load_featured_reviews
      @featured_reviews = Content::Review.where(visibility: true).where.not(priority: 0).order(:priority)[0..2]
    end

    def load_reviews
      @limit = REVIEW_PAGE_SIZE
      @reviews = Content::Review.where(visibility: true).order(priority: :asc).limit(@limit)
      @next_offset = @limit
      @has_more = Content::Review.count > @limit
    end

    def load_faqs
      @faq_limit = FAQ_PAGE_SIZE
      @faqs = Content::Faq.where(visible: true).order(:id).limit(@faq_limit)
      @faq_next_offset = @faq_limit
      @has_more_faqs = Content::Faq.where(visible: true).count > @faq_limit
    end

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
