# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Admin Dashboard', type: :request do
  include Devise::Test::IntegrationHelpers

  describe 'GET /dashboard/admin' do
    context 'when not logged in' do
      it 'redirects to login page' do
        get dashboard_admin_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'denies access' do
        get dashboard_admin_path
        expect(response).to redirect_to(root_path)
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }

      before { sign_in manager }

      it 'denies access' do
        get dashboard_admin_path
        expect(response).to redirect_to(root_path)
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before { sign_in admin }

      it 'returns a successful response' do
        get dashboard_admin_path
        expect(response).to have_http_status(:success)
      end

      it 'renders the admin dashboard' do
        get dashboard_admin_path
        expect(response.body).to include('admin-dashboard')
      end

      it 'contains the users section' do
        get dashboard_admin_path
        expect(response.body).to include('bi-people-fill')
      end

      it 'contains the registrations section' do
        get dashboard_admin_path
        expect(response.body).to include('bi-person-plus-fill')
      end

      it 'contains the questions section' do
        get dashboard_admin_path
        expect(response.body).to include('bi-question-circle-fill')
      end

      it 'contains the reviews section' do
        get dashboard_admin_path
        expect(response.body).to include('bi-chat-square-text')
      end
    end
  end

  describe 'GET /dashboard/admin/journey/:id' do
    let(:admin) { create(:user, :admin) }
    let!(:interest) { Interest.create!(email: 'test@example.com', ip_address: '192.168.1.1') }

    context 'when not logged in' do
      it 'redirects to login page' do
        get journey_dashboard_admin_path(id: interest.id)
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as admin' do
      before { sign_in admin }

      it 'returns a successful response' do
        get journey_dashboard_admin_path(id: interest.id)
        expect(response).to have_http_status(:success)
      end

      it 'shows page visits for the interest IP' do
        PageVisit.create!(ip_address: interest.ip_address, page_url: '/')
        get journey_dashboard_admin_path(id: interest.id)
        expect(response).to have_http_status(:success)
      end
    end
  end
end
