# frozen_string_literal: true

# app/controllers/public/reviews_controller.rb
module Public
  class ReviewsController < ApplicationController
    before_action :authenticate_user!, only: %i[toggle_visibility create]

    before_action :authorize_admin!, only: %i[toggle_visibility update_priority]

    def index
      @limit = 5
      @offset = params[:offset].to_i
      @reviews = visible_reviews
      @next_offset = @offset + @limit
      @has_more = Content::Review.count > @next_offset

      respond_to do |format|
        format.html
        format.turbo_stream
      end
    end

    def increment_views
      @review = Content::Review.find(params[:id])
      @review.update(views: @review.views + 1)

      head :no_content # We don't need to return HTML, just a success signal
    end

    def create
      @review = Content::Review.new(review_params)

      @review.user = current_user

      if @review.save
        redirect_to root_path, notice: 'Thank you! Your review has been submitted for moderation.'
      else
        redirect_to root_path, alert: 'There was an error with your submission. Please check all fields.'
      end
    end

    def toggle_visibility
      # POST call, toggles an indidivual posts visibility
      @review = Content::Review.find(params[:id])

      return unless @review.update(visibility: !@review.visibility)

      render json: { visibility: @review.visibility, status_text: @review.visibility ? 'Visible' : 'Hidden',
                     button_text: @review.visibility ? 'Hide' : 'Show' }
    end

    def update_priority
      @review = Content::Review.find(params[:id])
      new_priority = params[:priority].to_i

      error = validate_priority(new_priority)
      return render json: { success: false, error: error } if error

      @review.update(priority: new_priority)
      render json: { success: true, priority: @review.priority }
    end

    private

    def review_params
      params.expect(review: %i[name review_title review rating])
    end

    def visible_reviews
      Content::Review.where(visibility: true)
            .order(priority: :asc)
            .limit(@limit)
            .offset(@offset)
    end

    def validate_priority(priority)
      return 'Priority must be between 0 and 3' if priority.negative? || priority > 3
      return 'Maximum 3 featured reviews allowed' if priority.positive? && featured_count_excluding(@review) >= 3

      nil
    end

    def featured_count_excluding(review)
      Content::Review.where('priority > 0').where.not(id: review.id).count
    end

    def authorize_admin!
      return if current_user&.admin?

      render json: { error: 'Unauthorized access' }, status: :forbidden
    end
  end
end
