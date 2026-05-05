# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Dashboard::Account' do
  include Devise::Test::IntegrationHelpers

  describe 'GET /dashboard/account' do
    context 'when not logged in' do
      it 'redirects to login page' do
        get dashboard_account_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer, name: 'Test Customer') }

      before { sign_in customer }

      it 'returns a successful response' do
        get dashboard_account_path
        expect(response).to have_http_status(:success)
      end

      it 'displays the account settings page' do
        get dashboard_account_path
        expect(response.body).to include('Account Settings')
      end

      it 'displays the user name' do
        get dashboard_account_path
        expect(response.body).to include('Test Customer')
      end

      it 'displays the user email' do
        get dashboard_account_path
        expect(response.body).to include(customer.email)
      end

      it 'does not display the password in plain text' do
        get dashboard_account_path
        expect(response.body).not_to include('password12345')
        expect(response.body).to include('************')
      end

      it 'displays change buttons for each field' do
        get dashboard_account_path
        expect(response.body).to include('Change')
      end

      it 'includes a back button to the dashboard' do
        get dashboard_account_path
        expect(response.body).to include('Back to Dashboard')
      end

      it 'does not include old billing details on account settings' do
        get dashboard_account_path
        expect(response.body).not_to include('Billing Start')
        expect(response.body).not_to include('Billing Expiry')
      end

      it 'includes a link to the billing page' do
        get dashboard_account_path
        expect(response.body).to include('Billing')
        expect(response.body).to include(dashboard_billing_path)
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }

      before { sign_in manager }

      it 'returns a successful response' do
        get dashboard_account_path
        expect(response).to have_http_status(:success)
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before { sign_in admin }

      it 'returns a successful response' do
        get dashboard_account_path
        expect(response).to have_http_status(:success)
      end
    end
  end

  describe 'GET /dashboard/account/edit_name' do
    context 'when not logged in' do
      it 'redirects to login page' do
        get edit_name_dashboard_account_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'returns a successful response' do
        get edit_name_dashboard_account_path
        expect(response).to have_http_status(:success)
      end

      it 'displays the change name form' do
        get edit_name_dashboard_account_path
        expect(response.body).to include('Change Name')
      end

      it 'displays name input field' do
        get edit_name_dashboard_account_path
        expect(response.body).to include('New Name')
      end

      it 'displays name confirmation field' do
        get edit_name_dashboard_account_path
        expect(response.body).to include('Confirm Name')
      end
    end
  end

  describe 'GET /dashboard/account/edit_email' do
    context 'when not logged in' do
      it 'redirects to login page' do
        get edit_email_dashboard_account_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'returns a successful response' do
        get edit_email_dashboard_account_path
        expect(response).to have_http_status(:success)
      end

      it 'displays the change email form' do
        get edit_email_dashboard_account_path
        expect(response.body).to include('Change Email')
      end

      it 'displays email input field' do
        get edit_email_dashboard_account_path
        expect(response.body).to include('New Email')
      end

      it 'displays email confirmation field' do
        get edit_email_dashboard_account_path
        expect(response.body).to include('Confirm Email')
      end
    end
  end

  describe 'GET /dashboard/account/edit_password' do
    context 'when not logged in' do
      it 'redirects to login page' do
        get edit_password_dashboard_account_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'returns a successful response' do
        get edit_password_dashboard_account_path
        expect(response).to have_http_status(:success)
      end

      it 'displays the change password form' do
        get edit_password_dashboard_account_path
        expect(response.body).to include('Change Password')
      end

      it 'displays password input field' do
        get edit_password_dashboard_account_path
        expect(response.body).to include('New Password')
      end

      it 'displays password confirmation field' do
        get edit_password_dashboard_account_path
        expect(response.body).to include('Confirm Password')
      end

      it 'displays minimum password length hint' do
        get edit_password_dashboard_account_path
        expect(response.body).to include('12 characters minimum')
      end
    end
  end

  describe 'PATCH /dashboard/account/update_name' do
    context 'when not logged in' do
      it 'redirects to login page' do
        patch update_name_dashboard_account_path, params: { name: 'New Name', name_confirmation: 'New Name' }
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer, name: 'Old Name') }

      before { sign_in customer }

      context 'with matching name and confirmation' do
        it 'updates the name' do
          patch update_name_dashboard_account_path, params: { name: 'New Name', name_confirmation: 'New Name' }
          expect(customer.reload.name).to eq('New Name')
        end

        it 'redirects to account settings' do
          patch update_name_dashboard_account_path, params: { name: 'New Name', name_confirmation: 'New Name' }
          expect(response).to redirect_to(dashboard_account_path)
        end

        it 'sets a flash notice' do
          patch update_name_dashboard_account_path, params: { name: 'New Name', name_confirmation: 'New Name' }
          expect(flash[:notice]).to eq('Name was successfully updated.')
        end
      end

      context 'with mismatched name and confirmation' do
        it 'does not update the name' do
          patch update_name_dashboard_account_path, params: { name: 'New Name', name_confirmation: 'Different Name' }
          expect(customer.reload.name).to eq('Old Name')
        end

        it 'renders the edit name form' do
          patch update_name_dashboard_account_path, params: { name: 'New Name', name_confirmation: 'Different Name' }
          expect(response).to have_http_status(:unprocessable_content)
        end

        it 'sets a flash alert' do
          patch update_name_dashboard_account_path, params: { name: 'New Name', name_confirmation: 'Different Name' }
          expect(flash[:alert]).to include('do not match')
        end
      end
    end
  end

  describe 'PATCH /dashboard/account/update_email' do
    context 'when not logged in' do
      it 'redirects to login page' do
        patch update_email_dashboard_account_path,
              params: { email: 'new@example.com', email_confirmation: 'new@example.com' }
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer, email: 'old@example.com') }

      before { sign_in customer }

      context 'with matching email and confirmation' do
        it 'updates the email' do
          patch update_email_dashboard_account_path,
                params: { email: 'new@example.com', email_confirmation: 'new@example.com' }
          expect(customer.reload.email).to eq('new@example.com')
        end

        it 'redirects to account settings' do
          patch update_email_dashboard_account_path,
                params: { email: 'new@example.com', email_confirmation: 'new@example.com' }
          expect(response).to redirect_to(dashboard_account_path)
        end

        it 'sets a flash notice' do
          patch update_email_dashboard_account_path,
                params: { email: 'new@example.com', email_confirmation: 'new@example.com' }
          expect(flash[:notice]).to eq('Email was successfully updated.')
        end
      end

      context 'with mismatched email and confirmation' do
        it 'does not update the email' do
          patch update_email_dashboard_account_path,
                params: { email: 'new@example.com', email_confirmation: 'different@example.com' }
          expect(customer.reload.email).to eq('old@example.com')
        end

        it 'renders the edit email form' do
          patch update_email_dashboard_account_path,
                params: { email: 'new@example.com', email_confirmation: 'different@example.com' }
          expect(response).to have_http_status(:unprocessable_content)
        end

        it 'sets a flash alert' do
          patch update_email_dashboard_account_path,
                params: { email: 'new@example.com', email_confirmation: 'different@example.com' }
          expect(flash[:alert]).to include('do not match')
        end
      end

      context 'with invalid email' do
        it 'does not update with blank email' do
          patch update_email_dashboard_account_path, params: { email: '', email_confirmation: '' }
          expect(customer.reload.email).to eq('old@example.com')
        end

        it 'renders the edit email form for blank email' do
          patch update_email_dashboard_account_path, params: { email: '', email_confirmation: '' }
          expect(response).to have_http_status(:unprocessable_content)
        end
      end

      context 'with duplicate email' do
        before { create(:user, email: 'taken@example.com') }

        it 'does not update with duplicate email' do
          patch update_email_dashboard_account_path,
                params: { email: 'taken@example.com', email_confirmation: 'taken@example.com' }
          expect(customer.reload.email).to eq('old@example.com')
        end

        it 'renders the edit email form' do
          patch update_email_dashboard_account_path,
                params: { email: 'taken@example.com', email_confirmation: 'taken@example.com' }
          expect(response).to have_http_status(:unprocessable_content)
        end
      end
    end
  end

  describe 'PATCH /dashboard/account/update_password' do
    context 'when not logged in' do
      it 'redirects to login page' do
        patch update_password_dashboard_account_path,
              params: { password: 'newpassword12345', password_confirmation: 'newpassword12345' }
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      context 'with matching password and confirmation' do
        it 'updates the password' do
          old_password = customer.encrypted_password
          patch update_password_dashboard_account_path,
                params: { password: 'newpassword12345', password_confirmation: 'newpassword12345' }
          expect(customer.reload.encrypted_password).not_to eq(old_password)
        end

        it 'redirects to account settings' do
          patch update_password_dashboard_account_path,
                params: { password: 'newpassword12345', password_confirmation: 'newpassword12345' }
          expect(response).to redirect_to(dashboard_account_path)
        end

        it 'sets a flash notice' do
          patch update_password_dashboard_account_path,
                params: { password: 'newpassword12345', password_confirmation: 'newpassword12345' }
          expect(flash[:notice]).to eq('Password was successfully updated.')
        end

        it 'keeps the user signed in' do
          patch update_password_dashboard_account_path,
                params: { password: 'newpassword12345', password_confirmation: 'newpassword12345' }
          get dashboard_account_path
          expect(response).to have_http_status(:success)
        end
      end

      context 'with mismatched password and confirmation' do
        it 'does not update the password' do
          old_password = customer.encrypted_password
          patch update_password_dashboard_account_path,
                params: { password: 'newpassword12345', password_confirmation: 'different12345' }
          expect(customer.reload.encrypted_password).to eq(old_password)
        end

        it 'renders the edit password form' do
          patch update_password_dashboard_account_path,
                params: { password: 'newpassword12345', password_confirmation: 'different12345' }
          expect(response).to have_http_status(:unprocessable_content)
        end

        it 'sets a flash alert' do
          patch update_password_dashboard_account_path,
                params: { password: 'newpassword12345', password_confirmation: 'different12345' }
          expect(flash[:alert]).to include('do not match')
        end
      end

      context 'with too short password' do
        it 'does not update with short password' do
          old_password = customer.encrypted_password
          patch update_password_dashboard_account_path,
                params: { password: 'short', password_confirmation: 'short' }
          expect(customer.reload.encrypted_password).to eq(old_password)
        end

        it 'renders the edit password form' do
          patch update_password_dashboard_account_path,
                params: { password: 'short', password_confirmation: 'short' }
          expect(response).to have_http_status(:unprocessable_content)
        end
      end
    end
  end

  describe 'PATCH /dashboard/account/update_reminders' do
    context 'when not logged in' do
      it 'redirects to login page' do
        patch update_reminders_dashboard_account_path,
              params: { user: { reminder_time: '08:30', reminder_days: ['Monday'] } }
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'updates check-in reminder settings' do
        patch update_reminders_dashboard_account_path,
              params: { user: { reminder_time: '08:30', reminder_days: ['Monday', 'Wednesday'] } }

        customer.reload
        expect(customer.reminder_time.strftime('%H:%M')).to eq('08:30')
        expect(customer.reminder_days).to contain_exactly('Monday', 'Wednesday')
      end

      it 'updates charter reminder settings' do
        patch update_reminders_dashboard_account_path,
              params: { user: { charter_reminder_time: '10:00', charter_reminder_days: ['Tuesday', 'Thursday'] } }

        customer.reload
        expect(customer.charter_reminder_time.strftime('%H:%M')).to eq('10:00')
        expect(customer.charter_reminder_days).to contain_exactly('Tuesday', 'Thursday')
      end

      it 'redirects to account settings with notice' do
        patch update_reminders_dashboard_account_path,
              params: { user: { reminder_time: '08:30' } }

        expect(response).to redirect_to(dashboard_account_path)
        expect(flash[:notice]).to eq('Reminders were successfully updated.')
      end

      it 'renders edit form when reminder_time is missing and reminder_days are present' do
        patch update_reminders_dashboard_account_path,
              params: { user: { reminder_days: ['Monday'], reminder_time: '' } }

        expect(response).to have_http_status(:unprocessable_content)
      end

      it 'renders edit form when charter_reminder_time is missing and charter_reminder_days are present' do
        patch update_reminders_dashboard_account_path,
              params: { user: { charter_reminder_days: ['Monday'], charter_reminder_time: '' } }

        expect(response).to have_http_status(:unprocessable_content)
      end

      it 'strips blank values from reminder_days' do
        patch update_reminders_dashboard_account_path,
              params: { user: { reminder_days: ['Monday', '', 'Wednesday', ''], reminder_time: '08:30' } }

        customer.reload
        expect(customer.reminder_days).to contain_exactly('Monday', 'Wednesday')
      end

      it 'strips blank values from charter_reminder_days' do
        patch update_reminders_dashboard_account_path,
              params: { user: { charter_reminder_days: ['Tuesday', '', 'Thursday', ''], charter_reminder_time: '10:00' } }

        customer.reload
        expect(customer.charter_reminder_days).to contain_exactly('Tuesday', 'Thursday')
      end

      it 'allows clearing all reminder days' do
        customer.update!(reminder_days: ['Monday'], reminder_time: '08:30')

        patch update_reminders_dashboard_account_path,
              params: { user: { reminder_days: [''], reminder_time: '' } }

        customer.reload
        expect(customer.reminder_days).to be_empty
      end
    end
  end
end
