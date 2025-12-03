class FaqsController < ApplicationController
  def index
    @faqs = Faq.where(visible: true).order(:id)
  end

  def increment_click
    faq = Faq.find(params[:id])
    faq.increment!(:clicks)
    head :ok
  end

  def new
    @faq = Faq.new
  end

  def create
    @faq = Faq.new(faq_params)
    @faq.visible = false  # user-submitted questions are hidden by default

    if @faq.save
      redirect_to root_path, notice: "Your question has been submitted for review!"
    else
      flash.now[:alert] = "Please fix the errors below."
      render :new
    end
  end

  private

  def faq_params
    params.require(:faq).permit(:email, :question)
  end
end
