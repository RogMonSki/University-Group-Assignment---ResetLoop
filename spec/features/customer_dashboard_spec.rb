# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Customer Dashboard' do
  # NOTE: Due to ActiveRecord session store configuration, feature tests for
  # authenticated pages require additional setup. Authorization is tested in
  # request specs (spec/requests/dashboard/customer_spec.rb).
  # These tests verify the dashboard structure when accessed directly.

  describe 'dashboard content', :js do
    let(:customer) { create(:user, :customer) }

    before do
      login_as(customer, scope: :user)
      visit dashboard_customer_path
    end

    it 'renders the customer dashboard wrapper' do
      expect(page).to have_css('.customer-dashboard')
    end

    it 'displays a page heading' do
      within('.customer-dashboard') do
        expect(page).to have_css('h3')
      end
    end

    it 'displays a descriptive subtitle' do
      within('.customer-dashboard') do
        expect(page).to have_css('.text-muted')
      end
    end

    it 'displays a welcome card' do
      within('.customer-dashboard') do
        expect(page).to have_css('.card')
        expect(page).to have_css('h3')
      end
    end

    it 'displays an informational alert about upcoming features' do
      within('.customer-dashboard') do
        expect(page).to have_css('.alert.alert-info')
      end
    end

    it 'displays an Upgrade Plan link for free users' do
      within('.customer-dashboard') do
        expect(page).to have_link('Upgrade Plan')
      end
    end
  end

  describe 'upgrade plan link visibility', :js do
    context 'when on professional plan' do
      let(:customer) { create(:user, :customer) }

      before do
        customer.user_subscriptions.update!(plan_name: :professional)
        login_as(customer, scope: :user)
        visit dashboard_customer_path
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
        visit dashboard_customer_path
      end

      it 'does not display an Upgrade Plan link' do
        expect(page).not_to have_link('Upgrade Plan')
      end
    end
  end
end
