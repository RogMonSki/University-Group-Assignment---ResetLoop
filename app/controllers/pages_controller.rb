# frozen_string_literal: true

# Serves static pages including the home page and handles interest submissions.
class PagesController < ApplicationController
  # layout 'landing', only: [:home]
  before_action :register_page_visit, only: [:home]

  def home
    @faqs = Faq.where(visible: true).order(:id)
    @faq = Faq.new
    ahoy.track 'Landing Page View'

    @featured_reviews = Review.where(visibility: true).where.not(priority: 0).order(:priority)[0..2]

    # load the first 5 reviews for the reviews controller
    @limit = 5
    @reviews = Review.where(visibility: true).order(priority: :asc).limit(@limit)
    @next_offset = @limit
    @has_more = Review.count > @limit
  end

  def dashboard
    authenticate_user! # Have to login

    case current_user.role
    when 'admin'
      redirect_to dashboard_admin_path
    when 'manager'
      redirect_to dashboard_manager_path
    else
      redirect_to dashboard_customer_path
    end
  end

  def register_interest
    @interest = Interest.new
  end

  def submit_interest
    @interest = Interest.new(interest_params)
    @interest.ip_address = request.remote_ip

    if @interest.save
      redirect_to root_path, notice: 'Thank you for registering your interest'
    else
      render :register_interest
    end
  end

  private

  def interest_params
    params.expect(interest: %i[username email phone details])
  end

  def register_page_visit
    PageVisit.create(
      user: current_user,
      page_url: request.path,
      ip_address: request.remote_ip
    )
  end
end
