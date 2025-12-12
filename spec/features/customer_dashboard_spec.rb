# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Customer Dashboard', type: :feature do
  # NOTE: Due to ActiveRecord session store configuration, feature tests for
  # authenticated pages require additional setup. Authorization is tested in
  # request specs (spec/requests/dashboard/customer_spec.rb).
  # These tests verify the dashboard structure when accessed directly.

  describe 'dashboard content', js: true do
    let(:customer) { create(:user, :customer) }

    before do
      login_as(customer, scope: :user)
      visit dashboard_customer_path
    end

    it 'displays the customer dashboard heading' do
      expect(page).to have_content('Customer Dashboard')
    end

    it 'displays the welcome message' do
      expect(page).to have_content('Welcome to Your Dashboard')
    end

    it 'displays the placeholder description' do
      expect(page).to have_content('This is your personal customer dashboard')
    end

    it 'displays the coming soon notice' do
      expect(page).to have_content('Coming Soon')
    end

    it 'mentions future features' do
      expect(page).to have_content('Account settings')
      expect(page).to have_content('usage analytics')
      expect(page).to have_content('support tickets')
    end
  end
end
