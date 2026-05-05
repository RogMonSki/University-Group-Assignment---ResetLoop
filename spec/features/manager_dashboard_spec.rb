# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Manager Dashboard', :js do
  # NOTE: Authorization is tested in request specs (spec/requests/dashboard/manager_spec.rb).
  # These tests verify the dashboard structure and content.

  let(:manager) { create(:user, :manager) }

  before do
    # Create hover events
    create(:feature_event, feature_name: 'Lightning Fast', event_type: 'hover', duration: 1500)
    create(:feature_event, feature_name: 'Enterprise Security', event_type: 'hover', duration: 1200)
    create(:feature_event, feature_name: 'Advanced Analytics', event_type: 'hover', duration: 1800)

    # Create share events
    create(:feature_event, feature_name: 'Lightning Fast', event_type: 'share', platform: 'Twitter/X')
    create(:feature_event, feature_name: 'Enterprise Security', event_type: 'share', platform: 'LinkedIn')
    create(:feature_event, feature_name: 'Advanced Analytics', event_type: 'share', platform: 'Email')

    login_as(manager, scope: :user)
    visit dashboard_manager_path
  end

  describe 'page structure' do
    it 'renders the manager dashboard wrapper' do
      expect(page).to have_css('.manager-dashboard')
    end

    it 'displays a page heading' do
      within('.manager-dashboard') do
        expect(page).to have_css('h1')
      end
    end

    it 'displays a descriptive subtitle' do
      within('.manager-dashboard') do
        expect(page).to have_css('.text-muted')
      end
    end
  end

  describe 'traffic metrics section' do
    it 'displays traffic metrics section with heading' do
      within('.manager-dashboard') do
        expect(page).to have_css('h4', minimum: 1)
        expect(page).to have_css('.bi-graph-up')
      end
    end

    it 'displays chart and location cards' do
      within('.manager-dashboard') do
        expect(page).to have_css('.card', minimum: 2)
        expect(page).to have_css('.bi-calendar-week')
      end
    end

    it 'shows a geographic data section' do
      within('.manager-dashboard') do
        expect(page).to have_css('.bi-globe')
      end
    end
  end

  describe 'registration metrics section' do
    it 'displays the registration metrics section with icon' do
      within('.manager-dashboard') do
        expect(page).to have_css('.bi-person-plus')
      end
    end

    it 'displays registration section cards' do
      within('.manager-dashboard') do
        expect(page).to have_css('.bi-person-lines-fill')
      end
    end
  end

  describe 'subscription metrics section' do
    it 'displays the subscription metrics section with icon' do
      within('.manager-dashboard') do
        expect(page).to have_css('.bi-people')
      end
    end

    it 'displays subscription stats card' do
      within('.manager-dashboard') do
        expect(page).to have_css('.subscription-stats')
        expect(page).to have_css('.subscription-tier', minimum: 1)
      end
    end
  end

  describe 'engagement metrics section' do
    it 'displays the engagement metrics section with icon' do
      within('.manager-dashboard') do
        expect(page).to have_css('.bi-hand-index-thumb')
      end
    end

    it 'displays feature interest data from created events' do
      within('.manager-dashboard') do
        expect(page).to have_css('.feature-list')
        expect(page).to have_css('.feature-row', minimum: 1)
      end
    end

    it 'displays feature share data' do
      within('.manager-dashboard') do
        expect(page).to have_css('.share-stats')
        expect(page).to have_css('.share-row', minimum: 1)
      end
    end

    it 'displays feature share section' do
      within('.manager-dashboard') do
        expect(page).to have_css('.bi-share')
      end
    end

    it 'displays pricing interest section' do
      within('.manager-dashboard') do
        expect(page).to have_css('.pricing-stats')
        expect(page).to have_css('.pricing-tier', minimum: 1)
      end
    end
  end

  describe 'group metrics section' do
    before do
      owner = create(:user, :customer)
      create(:group, owner: owner, user_count: 1)
      create(:group, owner: owner, user_count: 5)

      visit dashboard_manager_path
    end

    it 'displays the group metrics section with icon' do
      within('.manager-dashboard') do
        expect(page).to have_css('.bi-people-fill')
      end
    end

    it 'displays the total groups card' do
      within('.manager-dashboard') do
        expect(page).to have_content('Total Groups')
        expect(page).to have_content('2')
      end
    end

    it 'displays the groups by size card' do
      within('.manager-dashboard') do
        expect(page).to have_content('Groups by Size')
        expect(page).to have_css('.group-size-row', minimum: 1)
      end
    end
  end

  describe 'check-in metrics section' do
    before do
      customer = create(:user, :customer)
      create(:check_in, :text, user: customer)
      create(:check_in, :video, user: customer)
      create(:check_in, :video, user: customer)
      create(:check_in, :photo, user: customer)

      visit dashboard_manager_path
    end

    it 'displays the check-in metrics section with icon' do
      within('.manager-dashboard') do
        expect(page).to have_css('.bi-clipboard-check')
      end
    end

    it 'displays the total check-ins card' do
      within('.manager-dashboard') do
        expect(page).to have_css('.check-in-stats')
        expect(page).to have_css('.check-in-type-row', minimum: 1)
      end
    end

    it 'displays the check-ins by timeframe card' do
      within('.manager-dashboard') do
        expect(page).to have_css('.check-in-week-row', minimum: 1)
        expect(page).to have_css('.check-in-month-row', minimum: 1)
      end
    end

    it 'displays average check-ins per active user' do
      within('.manager-dashboard') do
        expect(page).to have_content('Average per Active User')
        expect(page).to have_content('check-ins/user')
      end
    end

    it 'displays average check-ins per day' do
      within('.manager-dashboard') do
        expect(page).to have_content('Average Check-Ins per Day')
      end
    end

    it 'displays the check-in date filter form' do
      within('.manager-dashboard') do
        expect(page).to have_field('check_in_start_date')
        expect(page).to have_field('check_in_end_date')
        expect(page).to have_button('Filter')
      end
    end

    it 'displays the check-ins over time chart' do
      within('.manager-dashboard') do
        expect(page).to have_content('Check-Ins Over Time')
      end
    end
  end

  describe 'charter metrics section' do
    before do
      create(:charter, created_at: 1.week.ago)
      visit dashboard_manager_path
    end

    it 'displays the charter date filter form' do
      within('.manager-dashboard') do
        expect(page).to have_field('charter_start_date')
        expect(page).to have_field('charter_end_date')
        expect(page).to have_button('Filter')
      end
    end
  end
end
