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

      it 'displays the billing page' do
        get dashboard_billing_path
        expect(response.body).to include('Billing')
        expect(response.body).to include('Manage your subscription')
      end

      it 'displays the current plan' do
        get dashboard_billing_path
        expect(response.body).to include(customer.user_subscriptions.plan_name)
      end

      it 'does not show Cancel Plan for free users' do
        customer.user_subscriptions.update!(plan_name: :free, active: true)
        get dashboard_billing_path
        expect(response.body).not_to include('Cancel Plan')
      end

      it 'shows Cancel Plan for professional users' do
        customer.user_subscriptions.update!(plan_name: :professional, active: true)
        get dashboard_billing_path
        expect(response.body).to include('Cancel Plan')
      end

      it 'shows Cancel Plan for enterprise users' do
        customer.user_subscriptions.update!(plan_name: :enterprise, active: true)
        get dashboard_billing_path
        expect(response.body).to include('Cancel Plan')
      end

      it 'shows upgrade link for free users' do
        customer.user_subscriptions.update!(plan_name: :free)
        get dashboard_billing_path
        expect(response.body).to include('Upgrade Plan')
      end

      it 'shows upgrade link for professional users' do
        customer.user_subscriptions.update!(plan_name: :professional)
        get dashboard_billing_path
        expect(response.body).to include('Upgrade Plan')
      end

      it 'does not show upgrade link for enterprise users' do
        customer.user_subscriptions.update!(plan_name: :enterprise)
        get dashboard_billing_path
        expect(response.body).not_to include('Upgrade Plan')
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
