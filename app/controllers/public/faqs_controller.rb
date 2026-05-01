# frozen_string_literal: true

# Manages FAQ entries including creation, visibility toggling, and click tracking.
module Public
  class FaqsController < ApplicationController
    before_action :authenticate_user!, only: %i[update toggle_visibility destroy]
    before_action :require_admin, only: %i[update toggle_visibility destroy]
    before_action :set_faq, only: %i[update toggle_visibility destroy]

    def index
      @faqs = Content::Faq.where(visible: true).order(:id)
    end

    def increment_click
      faq = Content::Faq.find(params[:id])
      faq.update(clicks: faq.clicks + 1)
      head :ok
    end

    def new
      @faq = Content::Faq.new
    end

    def create
      @faq = Content::Faq.new(faq_params)
      @faq.visible = false

      if @faq.save
        redirect_to root_path, notice: 'Your question has been submitted for review!'
      else
        flash.now[:alert] = 'Please fix the errors below.'
        render :new
      end
    end

    def update
      if @faq.update(faq_update_params)
        redirect_to dashboard_admin_path, notice: 'FAQ updated successfully.'
      else
        flash[:alert] = 'Error updating FAQ.'
        redirect_to dashboard_admin_path
      end
    end

    def toggle_visibility
      @faq.update(visible: !@faq.visible)
      redirect_to dashboard_admin_path, notice: "FAQ #{@faq.visible? ? 'published' : 'unpublished'}."
    end

    def destroy
      @faq.destroy
      redirect_to dashboard_admin_path, notice: 'FAQ deleted successfully.'
    end

    private

    def set_faq
      @faq = Content::Faq.find(params[:id])
    end

    def faq_params
      params.expect(faq: %i[email question])
    end

    def faq_update_params
      params.expect(faq: %i[question answer visible])
    end

    def require_admin
      return if current_user&.admin?

      redirect_to root_path, alert: 'Access denied.'
    end
  end
end
