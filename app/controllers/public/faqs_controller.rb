# frozen_string_literal: true

# Manages FAQ entries including creation, visibility toggling, and click tracking.
module Public
  # Manages FAQ entries including creation, visibility toggling, and click tracking.
  class FaqsController < ApplicationController
    before_action :authenticate_user!, only: %i[update toggle_visibility destroy]
    before_action :set_faq, only: %i[update toggle_visibility destroy]

    def index
      set_faq_pagination
      @faqs = Content::Faq.where(visible: true).order(:id)
                          .limit(@faq_limit)
                          .offset(@faq_offset)
      @has_more_faqs = Content::Faq.where(visible: true).count > @faq_next_offset

      respond_to do |format|
        format.html { head :not_acceptable }
        format.turbo_stream
      end
    end

    def increment_click
      Content::Faq.increment_counter(:clicks, params[:id]) # rubocop:disable Rails/SkipsModelValidations
      head :ok
    end

    def new
      redirect_to root_path
    end

    def create
      @faq = Content::Faq.new(faq_params)
      @faq.visible = false

      if @faq.save
        redirect_to root_path, notice: 'Your question has been submitted for review!'
      else
        redirect_to root_path, alert: @faq.errors.full_messages.to_sentence
      end
    end

    def update
      authorize! :manage, @faq
      if @faq.update(faq_update_params)
        redirect_to dashboard_admin_path, notice: 'FAQ updated successfully.'
      else
        flash[:alert] = 'Error updating FAQ.'
        redirect_to dashboard_admin_path
      end
    end

    def toggle_visibility
      authorize! :manage, @faq
      @faq.update(visible: !@faq.visible)
      redirect_to dashboard_admin_path, notice: "FAQ #{@faq.visible? ? 'published' : 'unpublished'}."
    end

    def destroy
      authorize! :manage, @faq
      @faq.destroy
      redirect_to dashboard_admin_path, notice: 'FAQ deleted successfully.'
    end

    private

    def set_faq_pagination
      @faq_limit = 5
      @faq_offset = params.fetch(:offset, 0).to_i
      @faq_next_offset = @faq_offset + @faq_limit
    end

    def set_faq
      @faq = Content::Faq.find(params.expect(:id))
    end

    def faq_params
      params.expect(faq: %i[email question])
    end

    def faq_update_params
      params.expect(faq: %i[question answer visible])
    end
  end
end
