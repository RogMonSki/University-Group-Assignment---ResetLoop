# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Dashboard::Billing' do
  include Devise::Test::IntegrationHelpers

  describe 'GET /dashboard/billing' do
    context 'when not logged in' do
      it 'redirects to login page' do
        get dashboard_billing_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'returns a successful response' do
        get dashboard_billing_path
        expect(response).to have_http_status(:success)
      end

      it 'does not show cancel button for free users' do
        customer.user_subscriptions.update!(plan_name: :free, active: true)
        get dashboard_billing_path
        expect(response.body).not_to include('data-testid="cancel-plan-btn"')
      end

      it 'shows cancel button for professional users' do
        customer.user_subscriptions.update!(plan_name: :professional, active: true)
        get dashboard_billing_path
        expect(response.body).to include('data-testid="cancel-plan-btn"')
      end

      it 'shows cancel button for enterprise users' do
        customer.user_subscriptions.update!(plan_name: :enterprise, active: true)
        get dashboard_billing_path
        expect(response.body).to include('data-testid="cancel-plan-btn"')
      end

      it 'shows upgrade link for free users' do
        customer.user_subscriptions.update!(plan_name: :free)
        get dashboard_billing_path
        expect(response.body).to include('data-testid="upgrade-plan-link"')
      end

      it 'shows upgrade link for professional users' do
        customer.user_subscriptions.update!(plan_name: :professional)
        get dashboard_billing_path
        expect(response.body).to include('data-testid="upgrade-plan-link"')
      end

      it 'does not show upgrade link for enterprise users' do
        customer.user_subscriptions.update!(plan_name: :enterprise)
        get dashboard_billing_path
        expect(response.body).not_to include('data-testid="upgrade-plan-link"')
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }

      before { sign_in manager }

      it 'returns a successful response' do
        get dashboard_billing_path
        expect(response).to have_http_status(:success)
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before { sign_in admin }

      it 'returns a successful response' do
        get dashboard_billing_path
        expect(response).to have_http_status(:success)
      end
    end
  end
end
