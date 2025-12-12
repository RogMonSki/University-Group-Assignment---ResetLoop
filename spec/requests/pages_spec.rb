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
      expect(response.body).to include('Low-Friction Proof Mechanic')
      expect(response.body).to include('Reset Mechanic')
      # Only 3 features are currently displayed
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
      # Create featured reviews before making the request
      Review.create!(
        user: reviewer,
        name: 'Sarah Mitchell',
        review_title: 'Game Changer',
        review: 'ResetLoop gave our team a 40% increase in productivity.',
        rating: 5,
        visibility: true,
        priority: 1
      )
      Review.create!(
        user: reviewer,
        name: 'James Davidson',
        review_title: 'Best Investment',
        review: 'The best investment we made this year.',
        rating: 5,
        visibility: true,
        priority: 2
      )
      Review.create!(
        user: reviewer,
        name: 'Emily Watson',
        review_title: 'Outstanding Support',
        review: 'Outstanding support team and an intuitive interface.',
        rating: 5,
        visibility: true,
        priority: 3
      )
      get root_path # Re-request after creating reviews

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
        expect(response.body).to include('Thank you for registering your interest')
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
