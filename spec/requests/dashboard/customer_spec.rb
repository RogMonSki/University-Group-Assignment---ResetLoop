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
        expect(response.body).to include('customer-dashboard')
      end

      it 'contains a welcome card' do
        get dashboard_customer_path
        expect(response.body).to include('card')
      end

      it 'contains an informational alert' do
        get dashboard_customer_path
        expect(response.body).to include('alert-info')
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
        expect(response.body).to include('customer-dashboard')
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
        expect(response.body).to include('customer-dashboard')
      end
    end
  end

  describe 'PATCH /dashboard/customer/update_reminders' do
    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before do
        sign_in customer
      end

      context 'when enabling a reminder with valid parameters (Daily)' do
        let(:valid_params) do
          {
            user: {
              reminder_enabled: true,
              reminder_frequency: 'daily',
              reminder_time: '08:30'
            }
          }
        end

        it "updates the customer's reminder settings" do
          patch update_reminders_dashboard_customer_path, params: valid_params
          customer.reload

          expect(customer.reminder_enabled).to be_truthy
          expect(customer.reminder_frequency).to eq('daily')
          expect(customer.reminder_time.strftime('%H:%M')).to eq('08:30')
        end

        it 'redirects to the dashboard with a success notice' do
          patch update_reminders_dashboard_customer_path, params: valid_params

          expect(response).to redirect_to(dashboard_customer_path)
          expect(flash[:notice]).to be_present
        end
      end

      context 'when disabling/deleting the reminder' do
        before do
          customer.update!(reminder_enabled: true, reminder_frequency: 'weekly', reminder_time: '12:00')
        end

        let(:delete_params) do
          {
            user: {
              reminder_enabled: false,
              reminder_frequency: '',
              reminder_time: nil
            }
          }
        end

        it 'clears the settings and disables the reminder' do
          patch update_reminders_dashboard_customer_path, params: delete_params
          customer.reload

          expect(customer.reminder_enabled).to be_falsey
          expect(customer.reminder_frequency).to eq('')
        end
      end
    end
  end
end
