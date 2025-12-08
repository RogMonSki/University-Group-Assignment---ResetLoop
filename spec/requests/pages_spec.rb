require 'rails_helper'

RSpec.describe 'Pages', type: :request do
  describe 'GET / (home)' do
    before do
      get root_path
    end

    it 'returns a successful response' do
      expect(response).to have_http_status(:success)
    end

    it 'returns HTML content type' do
      expect(response.content_type).to include('text/html')
    end

    it 'contains the navigation' do
      expect(response.body).to include('landingNav')
      expect(response.body).to include('Features')
      expect(response.body).to include('Testimonials')
      expect(response.body).to include('Pricing')
      expect(response.body).to include('FAQ')
    end

    it 'contains the hero section' do
      expect(response.body).to include('hero-section')
      expect(response.body).to include('Habits that stick, without guilt.')
      expect(response.body).to include('with ResetLoop')
    end

    it 'contains the features section' do
      expect(response.body).to include('features-section')
      expect(response.body).to include('Lightning Fast')
      expect(response.body).to include('Enterprise Security')
      expect(response.body).to include('Advanced Analytics')
      expect(response.body).to include('Easy Integration')
      expect(response.body).to include('Team Collaboration')
      expect(response.body).to include('AI Automation')
    end

    it 'contains share functionality for features' do
      expect(response.body).to include('feature-share')
      expect(response.body).to include('twitter.com/intent/tweet')
      expect(response.body).to include('linkedin.com/sharing/share-offsite')
      expect(response.body).to include('mailto:')
    end

    it 'contains the stats section' do
      expect(response.body).to include('stats-section')
      expect(response.body).to include('10K+')
      expect(response.body).to include('99.9%')
      expect(response.body).to include('50M+')
      expect(response.body).to include('4.9/5')
    end

    it 'contains the testimonials section' do
      expect(response.body).to include('testimonials-section')
      expect(response.body).to include('Sarah Mitchell')
      expect(response.body).to include('James Davidson')
      expect(response.body).to include('Emily Watson')
    end

    it 'contains the pricing section' do
      expect(response.body).to include('pricing-section')
      expect(response.body).to include('Free')
      expect(response.body).to include('Professional')
      expect(response.body).to include('Enterprise')
      expect(response.body).to include('£0')
      expect(response.body).to include('£13')
      expect(response.body).to include('£25')
    end

    it 'contains the FAQ section' do
      expect(response.body).to include('faq-section')
      expect(response.body).to include('Frequently Asked Questions')
      expect(response.body).to include('faq-accordion')
    end

    it 'contains the CTA section' do
      expect(response.body).to include('cta-section')
      expect(response.body).to include('Ready to build habits that actually stick?')
    end

    it 'contains the footer' do
      expect(response.body).to include('landing-footer')
      expect(response.body).to include('footer-social')
    end

    it 'contains footer share links' do
      expect(response.body).to include('twitter.com/intent/tweet')
      expect(response.body).to include('linkedin.com/sharing/share-offsite')
      expect(response.body).to include('mailto:')
    end
  end
end
