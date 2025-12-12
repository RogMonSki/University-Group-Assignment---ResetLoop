# frozen_string_literal: true

# app/controllers/reviews_controller.rb
class ReviewsController < ApplicationController
  before_action :authenticate_user!, only: %i[toggle_visibility create]

  before_action :authorize_admin!, only: %i[toggle_visibility update_priority]
  def index
    @limit = 5
    @offset = params[:offset].to_i
    @reviews = Review.where(visibility: true)
                     .order(priority: :asc)
                     .limit(@limit)
                     .offset(@offset)

    @next_offset = @offset + @limit
    @has_more = Review.count > @next_offset

    respond_to do |format|
      format.html
      format.turbo_stream
    end
  end

  def increment_views
    @review = Review.find(params[:id])
    @review.increment!(:views)

    head :no_content # We don't need to return HTML, just a success signal
  end

  def create
    @review = Review.new(review_params)

    @review.user = current_user

    if @review.save
      redirect_to root_path, notice: 'Thank you! Your review has been submitted for moderation.'
    else
      redirect_to root_path, alert: 'There was an error with your submission. Please check all fields.'
    end
  end

  def toggle_visibility
    # POST call, toggles an indidivual posts visibility
    @review = Review.find(params[:id])

    return unless @review.update(visibility: !@review.visibility)

    render json: { visibility: @review.visibility, status_text: @review.visibility ? 'Visible' : 'Hidden',
                   button_text: @review.visibility ? 'Hide' : 'Show' }
  end

  def update_priority
    # find the review and fetch new priority
    @review = Review.find(params[:id])
    new_priority = params[:priority].to_i

    # validate priority and check we don't already have 3 reviews featured
    if new_priority.negative? || new_priority > 3
      render json: { success: false, error: 'Priority must be between 0 and 3' }
      return
    elsif new_priority.positive? && Review.where('priority > 0').where.not(id: @review.id).count >= 3
      render json: { success: false, error: 'Maximum 3 featured reviews allowed' }
      return
    end

    @review.update(priority: new_priority)
    render json: { success: true, priority: @review.priority }
  end

  private

  def review_params
    params.require(:review).permit(:name, :review_title, :review, :rating, :user_id)
  end

  def authorize_admin!
    return if current_user&.admin?

    render json: { error: 'Unauthorized access' }, status: :forbidden
  end
end
