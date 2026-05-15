# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Customer Dashboard' do
  # NOTE: Due to ActiveRecord session store configuration, feature tests for
  # authenticated pages require additional setup. Authorization is tested in
  # request specs (spec/requests/dashboard/customer_spec.rb).
  # These tests verify the dashboard structure when accessed directly.

  describe 'dashboard UI behavior', :js do
    let(:customer) { create(:user, :customer, :tutorial_completed) }

    before do
      login_as(customer, scope: :user)
      visit dashboard_customer_path
    end

    it 'renders the customer dashboard' do
      expect(page).to have_css('[data-testid="customer-dashboard"]')
    end

    it 'displays the check in button' do
      expect(page).to have_css('[data-testid="check-in-btn"]')
    end

    it 'displays the account settings link' do
      expect(page).to have_css('[data-testid="account-settings-link"]')
    end

    it 'displays the progress stats card' do
      expect(page).to have_css('[data-testid="progress-stats"]')
    end

    context 'when user has a check-in today' do
      before do
        create(:check_in, user: customer, created_at: Time.current)
        visit dashboard_customer_path
      end

      it 'shows the checked-in today badge' do
        expect(page).to have_css('[data-testid="checked-in-today-badge"]')
      end
    end

    context 'when user has no solo charter' do
      it 'shows the Create Charter link' do
        expect(page).to have_css('[data-testid="create-charter-link"]')
      end

      it 'shows the Create Group link' do
        expect(page).to have_css('[data-testid="create-group-link"]')
      end
    end

    context 'when user has a solo charter' do
      before do
        create(:charter, :solo, user: customer)
        visit dashboard_customer_path
      end

      it 'does not show the Create Charter link' do
        expect(page).not_to have_css('[data-testid="create-charter-link"]')
      end
    end

    context 'when user belongs to a group' do
      before do
        create(:group, owner: customer)
        visit dashboard_customer_path
      end

      it 'shows My Groups instead of Create Group' do
        expect(page).to have_css('[data-testid="my-groups-link"]')
        expect(page).not_to have_css('[data-testid="create-group-link"]')
      end
    end
  end
end
