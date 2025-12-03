class PagesController < ApplicationController
  layout 'landing', only: [:home]

  def home
    @faqs = Faq.where(visible: true).order(:id)
    @faq = Faq.new
  end

end
