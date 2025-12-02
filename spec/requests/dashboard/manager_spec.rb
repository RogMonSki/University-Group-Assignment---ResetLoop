require 'rails_helper'

RSpec.describe 'Manager Dashboard', type: :request do
  include Devise::Test::IntegrationHelpers

  describe 'GET /dashboard/manager' do
    context 'when not logged in' do
      it 'redirects to login page' do
        get dashboard_manager_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'denies access' do
        get dashboard_manager_path
        expect(response).to have_http_status(:forbidden)
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }

      before { sign_in manager }

      it 'returns a successful response' do
        get dashboard_manager_path
        expect(response).to have_http_status(:success)
      end

      it 'renders the manager dashboard' do
        get dashboard_manager_path
        expect(response.body).to include('Manager Dashboard')
      end

      it 'contains traffic metrics section' do
        get dashboard_manager_path
        expect(response.body).to include('Traffic Metrics')
        expect(response.body).to include('Page Visits Over Time')
        expect(response.body).to include('Page Visits by Location')
      end

      it 'contains registration metrics section' do
        get dashboard_manager_path
        expect(response.body).to include('Registration Metrics')
        expect(response.body).to include('Registrations Over Time')
        expect(response.body).to include('Registrations by Location')
      end

      it 'contains engagement metrics section' do
        get dashboard_manager_path
        expect(response.body).to include('Engagement Metrics')
        expect(response.body).to include('Feature Interests')
        expect(response.body).to include('Feature Shares')
        expect(response.body).to include('Pricing Interest')
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before { sign_in admin }

      it 'returns a successful response' do
        get dashboard_manager_path
        expect(response).to have_http_status(:success)
      end

      it 'renders the manager dashboard' do
        get dashboard_manager_path
        expect(response.body).to include('Manager Dashboard')
      end
    end
  end
end
