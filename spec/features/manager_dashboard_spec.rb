# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Manager Dashboard', :js do
  let(:manager) { create(:user, :manager) }

  before do
    create(:feature_event, feature_name: 'Lightning Fast', event_type: 'hover', duration: 1500)
    create(:feature_event, feature_name: 'Enterprise Security', event_type: 'hover', duration: 1200)
    create(:feature_event, feature_name: 'Advanced Analytics', event_type: 'hover', duration: 1800)

    create(:feature_event, feature_name: 'Lightning Fast', event_type: 'share', platform: 'Twitter/X')
    create(:feature_event, feature_name: 'Enterprise Security', event_type: 'share', platform: 'LinkedIn')
    create(:feature_event, feature_name: 'Advanced Analytics', event_type: 'share', platform: 'Email')

    login_as(manager, scope: :user)
    visit dashboard_manager_path
  end

  describe 'page structure' do
    it 'renders the privileged dashboard wrapper' do
      expect(page).to have_css('.privileged-dashboard')
    end

    it 'displays a page heading' do
      within('.privileged-dashboard') do
        expect(page).to have_css('h1')
      end
    end

    it 'displays a descriptive subtitle' do
      within('.privileged-dashboard') do
        expect(page).to have_css('.text-muted')
      end
    end

    it 'renders accordion with sections' do
      expect(page).to have_css('#dashboard-accordion')
      expect(page).to have_css('summary', minimum: 2)
    end

    it 'shows the first section open by default' do
      expect(page).to have_css('details[open]', count: 1)
    end
  end

  describe 'traffic metrics section' do
    it 'displays chart and location cards' do
      within('details#traffic') do
        expect(page).to have_css('.card', minimum: 2)
        expect(page).to have_css('.bi-calendar-week')
      end
    end

    it 'shows a geographic data section' do
      within('details#traffic') do
        expect(page).to have_css('.bi-globe')
      end
    end
  end

  describe 'registration metrics section' do
    before do
      find('summary', text: 'Registrations').click
    end

    it 'displays registration section cards' do
      within('details#registrations') do
        expect(page).to have_css('.bi-person-lines-fill')
      end
    end
  end

  describe 'subscription metrics section' do
    before do
      find('summary', text: 'Subscriptions').click
    end

    it 'displays subscription stats card' do
      within('details#subscriptions') do
        expect(page).to have_css('.subscription-stats')
        expect(page).to have_css('.subscription-tier', minimum: 1)
      end
    end
  end

  describe 'engagement metrics section' do
    before do
      find('summary', text: 'Engagement').click
    end

    it 'displays feature interest data from created events' do
      within('details#engagement') do
        expect(page).to have_css('.feature-list')
        expect(page).to have_css('.feature-row', minimum: 1)
      end
    end

    it 'displays feature share data' do
      within('details#engagement') do
        expect(page).to have_css('.share-stats')
        expect(page).to have_css('.share-row', minimum: 1)
      end
    end

    it 'displays feature share section icon' do
      within('details#engagement') do
        expect(page).to have_css('.bi-share')
      end
    end

    it 'displays pricing interest section' do
      within('details#engagement') do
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
      find('summary', text: 'Groups').click
    end

    it 'displays the total groups card' do
      within('details#groups') do
        expect(page).to have_content('Total Groups')
        expect(page).to have_content('2')
      end
    end

    it 'displays the groups by size card' do
      within('details#groups') do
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
      find('summary', text: 'Check-ins').click
    end

    it 'displays the total check-ins card' do
      within('details#check_ins') do
        expect(page).to have_css('.check-in-stats')
        expect(page).to have_css('.check-in-type-row', minimum: 1)
      end
    end

    it 'displays the check-ins by timeframe card' do
      within('details#check_ins') do
        expect(page).to have_css('.check-in-week-row', minimum: 1)
        expect(page).to have_css('.check-in-month-row', minimum: 1)
      end
    end

    it 'displays average check-ins per active user' do
      within('details#check_ins') do
        expect(page).to have_content('Average per Active User')
        expect(page).to have_content('check-ins/user')
      end
    end

    it 'displays average check-ins per day' do
      within('details#check_ins') do
        expect(page).to have_content('Average Check-Ins per Day')
      end
    end

    it 'displays the check-in date filter form' do
      within('details#check_ins') do
        expect(page).to have_field('check_in_start_date')
        expect(page).to have_field('check_in_end_date')
        expect(page).to have_button('Filter')
      end
    end

    it 'displays the check-ins over time chart' do
      within('details#check_ins') do
        expect(page).to have_content('Check-Ins Over Time')
      end
    end
  end

  describe 'charter metrics section' do
    before do
      create(:charter, created_at: 1.week.ago)
      visit dashboard_manager_path
      find('summary', text: 'Charters').click
    end

    it 'displays the charter date filter form' do
      within('details#charters') do
        expect(page).to have_field('charter_start_date')
        expect(page).to have_field('charter_end_date')
        expect(page).to have_button('Filter')
      end
    end
  end
end
