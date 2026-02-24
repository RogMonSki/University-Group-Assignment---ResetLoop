# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Pages', type: :request do
  include Devise::Test::IntegrationHelpers

  describe 'GET / (home)' do
    let(:reviewer) { create(:user, :customer) }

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
      expect(response.body).to include('navbar-brand')
      expect(response.body).to include('nav-link')
    end

    it 'contains the hero section' do
      expect(response.body).to include('hero-section')
      expect(response.body).to include('hero-title')
      expect(response.body).to include('hero-subtitle')
    end

    it 'contains the features section with feature cards' do
      expect(response.body).to include('features-section')
      expect(response.body).to include('feature-card')
      expect(response.body).to include('feature-title')
      expect(response.body).to include('feature-description')
    end

    it 'contains share functionality for features' do
      expect(response.body).to include('feature-share')
      expect(response.body).to include('twitter.com/intent/tweet')
      expect(response.body).to include('linkedin.com/sharing/share-offsite')
      expect(response.body).to include('mailto:')
    end

    it 'contains the stats section with stat items' do
      expect(response.body).to include('stats-section')
      expect(response.body).to include('stat-item')
      expect(response.body).to include('stat-number')
      expect(response.body).to include('stat-label')
    end

    it 'contains the testimonials section' do
      expect(response.body).to include('testimonials-section')
    end

    it 'renders created reviews in the testimonials section' do
      3.times do |i|
        Review.create!(
          user: reviewer,
          name: "Reviewer #{i}",
          review_title: "Review Title #{i}",
          review: "Test review content #{i}",
          rating: 5,
          visibility: true,
          priority: i + 1
        )
      end
      get root_path

      expect(response.body).to include('testimonial-card')
      expect(response.body).to include('testimonial-text')
    end

    it 'contains the pricing section with pricing cards' do
      expect(response.body).to include('pricing-section')
      expect(response.body).to include('pricing-card')
      expect(response.body).to include('pricing-name')
      expect(response.body).to include('price-amount')
      expect(response.body).to include('pricing-features')
    end

    it 'contains the FAQ section with accordion' do
      expect(response.body).to include('faq-section')
      expect(response.body).to include('faq-accordion')
    end

    it 'contains the CTA section' do
      expect(response.body).to include('cta-section')
      expect(response.body).to include('cta-title')
    end

    it 'contains the footer with social links' do
      expect(response.body).to include('landing-footer')
      expect(response.body).to include('footer-social')
    end

    it 'contains footer share links' do
      expect(response.body).to include('twitter.com/intent/tweet')
      expect(response.body).to include('linkedin.com/sharing/share-offsite')
      expect(response.body).to include('mailto:')
    end
  end

  describe 'GET /register_interest' do
    it 'returns a successful response' do
      get register_interest_path
      expect(response).to have_http_status(:success)
    end

    it 'displays the registration form' do
      get register_interest_path
      expect(response.body).to include('interest')
    end
  end

  describe 'POST /register_interest (submit_interest)' do
    context 'with valid params' do
      let(:valid_params) do
        {
          interest: {
            username: 'testuser',
            email: 'test@example.com',
            phone: '1234567890',
            details: 'I want to learn more about this product'
          }
        }
      end

      it 'creates a new interest' do
        expect do
          post submit_interest_path, params: valid_params
        end.to change(Interest, :count).by(1)
      end

      it 'stores the IP address' do
        post submit_interest_path, params: valid_params
        expect(Interest.last.ip_address).to be_present
      end

      it 'redirects to root with success notice' do
        post submit_interest_path, params: valid_params
        expect(response).to redirect_to(root_path)
        follow_redirect!
        expect(flash[:notice]).to be_present
      end
    end

    context 'with invalid params' do
      it 'renders register_interest on failure' do
        allow_any_instance_of(Interest).to receive(:save).and_return(false)
        post submit_interest_path, params: { interest: { email: '' } }
        expect(response).to have_http_status(:success)
      end
    end
  end

  describe 'GET /dashboard' do
    context 'when not logged in' do
      it 'redirects to login' do
        get dashboard_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before { sign_in admin }

      it 'redirects to admin dashboard' do
        get dashboard_path
        expect(response).to redirect_to(dashboard_admin_path)
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }

      before { sign_in manager }

      it 'redirects to manager dashboard' do
        get dashboard_path
        expect(response).to redirect_to(dashboard_manager_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'redirects to customer dashboard' do
        get dashboard_path
        expect(response).to redirect_to(dashboard_customer_path)
      end
    end
  end
end
