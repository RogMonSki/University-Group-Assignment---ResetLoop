class PagesController < ApplicationController

  def home
    @faqs = Faq.where(visible: true).order(:id)
    @faq = Faq.new
  end

end
