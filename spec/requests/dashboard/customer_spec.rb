# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Customer Dashboard', type: :request do
  include Devise::Test::IntegrationHelpers

  describe 'GET /dashboard/customer' do
    context 'when not logged in' do
      it 'redirects to login page' do
        get dashboard_customer_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'returns a successful response' do
        get dashboard_customer_path
        expect(response).to have_http_status(:success)
      end

      it 'renders the customer dashboard' do
        get dashboard_customer_path
        expect(response.body).to include('Customer Dashboard')
      end

      it 'contains the welcome message' do
        get dashboard_customer_path
        expect(response.body).to include('Welcome to Your Dashboard')
      end

      it 'contains the coming soon notice' do
        get dashboard_customer_path
        expect(response.body).to include('Coming Soon')
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }

      before { sign_in manager }

      it 'returns a successful response' do
        get dashboard_customer_path
        expect(response).to have_http_status(:success)
      end

      it 'renders the customer dashboard' do
        get dashboard_customer_path
        expect(response.body).to include('Customer Dashboard')
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before { sign_in admin }

      it 'returns a successful response' do
        get dashboard_customer_path
        expect(response).to have_http_status(:success)
      end

      it 'renders the customer dashboard' do
        get dashboard_customer_path
        expect(response.body).to include('Customer Dashboard')
      end
    end
  end
end
