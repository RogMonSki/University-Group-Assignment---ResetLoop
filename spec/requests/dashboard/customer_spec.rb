# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Customer Dashboard' do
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
        expect(response.body).to include('data-testid="customer-dashboard"')
      end
    end

    context 'when purging expired check-ins on dashboard load' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'does not destroy check-ins within 365 days for the free plan' do
        freeze_time do
          old = create(:check_in, user: customer, created_at: 8.days.ago)
          fresh = create(:check_in, user: customer, created_at: 6.days.ago)

          get dashboard_customer_path

          expect(CheckIn.exists?(old.id)).to be true
          expect(CheckIn.exists?(fresh.id)).to be true
        end
      end

      it 'does not destroy check-ins within 365 days for the professional plan' do
        freeze_time do
          customer.user_subscriptions.update!(plan_name: :professional)
          old = create(:check_in, user: customer, created_at: 91.days.ago)
          fresh = create(:check_in, user: customer, created_at: 89.days.ago)

          get dashboard_customer_path

          expect(CheckIn.exists?(old.id)).to be true
          expect(CheckIn.exists?(fresh.id)).to be true
        end
      end

      it 'destroys check-ins older than 365 days for the enterprise plan' do
        freeze_time do
          customer.user_subscriptions.update!(plan_name: :enterprise)
          expired = create(:check_in, user: customer, created_at: 366.days.ago)
          fresh   = create(:check_in, user: customer, created_at: 364.days.ago)

          get dashboard_customer_path

          expect(CheckIn.exists?(expired.id)).to be false
          expect(CheckIn.exists?(fresh.id)).to be true
        end
      end

      it 'does not destroy check-ins belonging to other users' do
        freeze_time do
          other          = create(:user, :customer)
          other_check_in = create(:check_in, user: other, created_at: 366.days.ago)

          get dashboard_customer_path

          expect(CheckIn.exists?(other_check_in.id)).to be true
        end
      end
    end

    context 'when displaying check-ins based on plan retention' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'hides check-ins older than the free plan retention from the dashboard' do
        freeze_time do
          create(:check_in, user: customer, created_at: 8.days.ago, title: 'Hidden Old Check-In')
          create(:check_in, user: customer, created_at: 6.days.ago, title: 'Visible Fresh Check-In')

          get dashboard_customer_path

          expect(response.body).not_to include('Hidden Old Check-In')
          expect(response.body).to include('Visible Fresh Check-In')
        end
      end

      it 'shows more check-ins after upgrading from free to professional' do
        freeze_time do
          old = create(:check_in, user: customer, created_at: 30.days.ago)
          get dashboard_customer_path
          expect(response.body).not_to include(old.title)

          customer.user_subscriptions.update!(plan_name: :professional)
          get dashboard_customer_path
          expect(response.body).to include(old.title)
        end
      end

      it 'counts only visible check-ins in total_check_ins' do
        freeze_time do
          create(:check_in, user: customer, created_at: 8.days.ago)
          create(:check_in, user: customer, created_at: 6.days.ago)

          get dashboard_customer_path
          expect(response.body).to include('data-total="1"')
        end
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
        expect(response.body).to include('data-testid="customer-dashboard"')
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
        expect(response.body).to include('data-testid="customer-dashboard"')
      end
    end

    describe 'POST /dashboard/customer/checkout' do
      context 'when not logged in' do
        it 'redirects to login page' do
          post checkout_dashboard_customer_path, params: { plan: 'professional' }
          expect(response).to redirect_to(new_user_session_path)
        end
      end

      context 'when logged in as customer' do
        let(:customer) { create(:user, :customer) }

        before { sign_in customer }

        it 'updates subscription to the selected valid plan and activates it' do
          customer.user_subscriptions.update!(plan_name: :free, active: false)

          post checkout_dashboard_customer_path, params: { plan: 'professional' }

          customer.user_subscriptions.reload
          expect(customer.user_subscriptions.plan_name).to eq('professional')
          expect(customer.user_subscriptions.active).to be(true)
        end

        it 'redirects to customer dashboard with success notice for valid plan' do
          post checkout_dashboard_customer_path, params: { plan: 'professional' }

          expect(response).to redirect_to(dashboard_customer_path)
          follow_redirect!
          expect(response.body).to include('Plan updated successfully.')
        end

        it 'rejects invalid plan and redirects to plans page with alert' do
          previous_plan = customer.user_subscriptions.plan_name
          previous_active = customer.user_subscriptions.active

          post checkout_dashboard_customer_path, params: { plan: 'invalid-plan' }

          expect(response).to redirect_to(plans_dashboard_customer_path)
          follow_redirect!
          expect(response.body).to include('Invalid plan selected.')

          customer.user_subscriptions.reload
          expect(customer.user_subscriptions.plan_name).to eq(previous_plan)
          expect(customer.user_subscriptions.active).to eq(previous_active)
        end

        it 'updates billing dates on successful checkout' do
          previous_started_at = customer.user_subscriptions.started_at
          previous_expires_at = customer.user_subscriptions.expires_at

          post checkout_dashboard_customer_path, params: { plan: 'professional' }

          customer.user_subscriptions.reload
          expect(customer.user_subscriptions.started_at).to be_present
          expect(customer.user_subscriptions.expires_at).to be_present
          expect(customer.user_subscriptions.started_at).not_to eq(previous_started_at)
          expect(customer.user_subscriptions.expires_at).not_to eq(previous_expires_at)
        end
      end

      context 'when logged in as manager' do
        let(:manager) { create(:user, :manager) }

        before { sign_in manager }

        it 'allows checkout and redirects to customer dashboard for valid plan' do
          post checkout_dashboard_customer_path, params: { plan: 'professional' }

          expect(response).to redirect_to(dashboard_customer_path)
        end
      end

      context 'when logged in as admin' do
        let(:admin) { create(:user, :admin) }

        before { sign_in admin }

        it 'allows checkout and redirects to customer dashboard for valid plan' do
          post checkout_dashboard_customer_path, params: { plan: 'professional' }

          expect(response).to redirect_to(dashboard_customer_path)
        end
      end
    end

    describe 'DELETE /dashboard/customer/cancel' do
      context 'when not logged in' do
        it 'redirects to login page' do
          delete cancel_dashboard_customer_path
          expect(response).to redirect_to(new_user_session_path)
        end
      end

      context 'when logged in as customer' do
        let(:customer) { create(:user, :customer) }

        before { sign_in customer }

        it 'rejects cancellation for free plan users' do
          customer.user_subscriptions.update!(plan_name: :free, active: true)

          delete cancel_dashboard_customer_path

          expect(response).to redirect_to(dashboard_customer_path)
          follow_redirect!
          expect(response.body).to include('The free plan cannot be cancelled.')
        end

        it 'downgrades plan to free and deactivates subscription' do
          customer.user_subscriptions.update!(plan_name: :professional, active: true)

          delete cancel_dashboard_customer_path

          customer.user_subscriptions.reload
          expect(customer.user_subscriptions.plan_name).to eq('free')
          expect(customer.user_subscriptions.active).to be(false)
        end

        it 'redirects to customer dashboard with success notice' do
          customer.user_subscriptions.update!(plan_name: :professional, active: true)

          delete cancel_dashboard_customer_path

          expect(response).to redirect_to(dashboard_customer_path)
          follow_redirect!
          expect(response.body).to include('Plan cancelled successfully.')
        end

        it 'updates billing dates on cancellation' do
          customer.user_subscriptions.update!(plan_name: :professional, active: true)
          previous_started_at = customer.user_subscriptions.started_at
          previous_expires_at = customer.user_subscriptions.expires_at

          delete cancel_dashboard_customer_path

          customer.user_subscriptions.reload
          expect(customer.user_subscriptions.started_at).to be_present
          expect(customer.user_subscriptions.expires_at).to be_present
          expect(customer.user_subscriptions.started_at).not_to eq(previous_started_at)
          expect(customer.user_subscriptions.expires_at).not_to eq(previous_expires_at)
        end
      end

      context 'when logged in as manager' do
        let(:manager) { create(:user, :manager) }

        before { sign_in manager }

        it 'allows cancellation and redirects to customer dashboard' do
          manager.user_subscriptions.update!(plan_name: :professional, active: true)

          delete cancel_dashboard_customer_path

          expect(response).to redirect_to(dashboard_customer_path)
        end
      end

      context 'when logged in as admin' do
        let(:admin) { create(:user, :admin) }

        before { sign_in admin }

        it 'allows cancellation and redirects to customer dashboard' do
          admin.user_subscriptions.update!(plan_name: :professional, active: true)

          delete cancel_dashboard_customer_path

          expect(response).to redirect_to(dashboard_customer_path)
        end
      end
    end
  end
end
