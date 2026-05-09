# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Pages' do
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

    it 'renders all major landing page sections' do
      %w[hero-section features-section stats-section testimonials-section pricing-section faq-section
         cta-section].each do |section|
        expect(response.body).to include("data-testid=\"#{section}\"")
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
