# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Account Settings' do
  describe 'account settings button on customer dashboard', :js do
    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before do
        login_as(customer, scope: :user)
        visit dashboard_customer_path
      end

      it 'displays the account settings button' do
        expect(page).to have_link('Account Settings')
      end

      it 'navigates to account settings when clicked' do
        click_link 'Account Settings'
        expect(page).to have_content('Account Settings')
        expect(page).to have_content('Manage your account details')
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }

      before do
        login_as(manager, scope: :user)
        visit dashboard_customer_path
      end

      it 'displays the account settings button' do
        expect(page).to have_link('Account Settings')
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before do
        login_as(admin, scope: :user)
        visit dashboard_customer_path
      end

      it 'displays the account settings button' do
        expect(page).to have_link('Account Settings')
      end
    end
  end

  describe 'account settings page', :js do
    let(:customer) { create(:user, :customer, name: 'Test Customer', email: 'testcustomer@example.com') }

    before do
      login_as(customer, scope: :user)
      visit dashboard_account_path
    end

    it 'displays the user name' do
      expect(page).to have_content('Test Customer')
    end

    it 'displays the user email' do
      expect(page).to have_content('testcustomer@example.com')
    end

    it 'displays masked password' do
      expect(page).to have_content('************')
    end

    it 'displays change buttons for each field' do
      within('.account-settings') do
        expect(page).to have_link('Change', count: 3)
        expect(page).to have_link('Manage', count: 1)
      end
    end

    it 'displays a link to billing' do
      expect(page).to have_link('Manage')
      expect(page).to have_content('Billing')
    end

    it 'displays an Upgrade Plan link for free users' do
      expect(page).to have_link('Upgrade Plan')
    end

    it 'displays a back button to the dashboard' do
      expect(page).to have_link('Back to Dashboard')
    end

    it 'navigates back to dashboard when back button is clicked' do
      click_link 'Back to Dashboard'
      expect(page).to have_content('Customer Dashboard')
    end
  end

  describe 'upgrade plan link visibility', :js do
    context 'when on professional plan' do
      let(:customer) { create(:user, :customer) }

      before do
        customer.user_subscriptions.update!(plan_name: :professional)
        login_as(customer, scope: :user)
        visit dashboard_account_path
      end

      it 'displays an Upgrade Plan link' do
        expect(page).to have_link('Upgrade Plan')
      end
    end

    context 'when on enterprise plan' do
      let(:customer) { create(:user, :customer) }

      before do
        customer.user_subscriptions.update!(plan_name: :enterprise)
        login_as(customer, scope: :user)
        visit dashboard_account_path
      end

      it 'does not display an Upgrade Plan link' do
        expect(page).not_to have_link('Upgrade Plan')
      end
    end
  end

  describe 'changing name', :js do
    let(:customer) { create(:user, :customer, name: 'Old Name') }

    before do
      login_as(customer, scope: :user)
      visit edit_name_dashboard_account_path
    end

    it 'displays the change name form' do
      expect(page).to have_content('Change Name')
      expect(page).to have_field('name')
      expect(page).to have_field('name_confirmation')
    end

    it 'updates the name when form is submitted with matching values' do
      fill_in 'name', with: 'New Name'
      fill_in 'name_confirmation', with: 'New Name'
      click_button 'Update Name'

      expect(page).to have_content('Name was successfully updated.')
      expect(page).to have_content('New Name')
    end

    it 'shows an error when names do not match' do
      fill_in 'name', with: 'New Name'
      fill_in 'name_confirmation', with: 'Different Name'
      click_button 'Update Name'

      expect(page).to have_content('do not match')
    end

    it 'has a cancel button back to account settings' do
      expect(page).to have_link('Cancel')
    end
  end

  describe 'changing email', :js do
    let(:customer) { create(:user, :customer, email: 'old@example.com') }

    before do
      login_as(customer, scope: :user)
      visit edit_email_dashboard_account_path
    end

    it 'displays the change email form' do
      expect(page).to have_content('Change Email')
      expect(page).to have_field('email')
      expect(page).to have_field('email_confirmation')
    end

    it 'updates the email when form is submitted with matching values' do
      fill_in 'email', with: 'new@example.com'
      fill_in 'email_confirmation', with: 'new@example.com'
      click_button 'Update Email'

      expect(page).to have_content('Email was successfully updated.')
      expect(page).to have_content('new@example.com')
    end

    it 'shows an error when emails do not match' do
      fill_in 'email', with: 'new@example.com'
      fill_in 'email_confirmation', with: 'different@example.com'
      click_button 'Update Email'

      expect(page).to have_content('do not match')
    end

    it 'has a cancel button back to account settings' do
      expect(page).to have_link('Cancel')
    end
  end

  describe 'changing password', :js do
    let(:customer) { create(:user, :customer) }

    before do
      login_as(customer, scope: :user)
      visit edit_password_dashboard_account_path
    end

    it 'displays the change password form' do
      expect(page).to have_content('Change Password')
      expect(page).to have_field('password')
      expect(page).to have_field('password_confirmation')
    end

    it 'displays the minimum password length hint' do
      expect(page).to have_content('12 characters minimum')
    end

    it 'updates the password when form is submitted with matching values' do
      fill_in 'password', with: 'newpassword12345'
      fill_in 'password_confirmation', with: 'newpassword12345'
      click_button 'Update Password'

      expect(page).to have_content('Password was successfully updated.')
    end

    it 'shows an error when passwords do not match' do
      fill_in 'password', with: 'newpassword12345'
      fill_in 'password_confirmation', with: 'different12345'
      click_button 'Update Password'

      expect(page).to have_content('do not match')
    end

    it 'has a cancel button back to account settings' do
      expect(page).to have_link('Cancel')
    end
  end
end
