# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Manager Dashboard', :js do
  let(:manager) { create(:user, :manager, :tutorial_completed) }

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
    it 'renders the privileged dashboard' do
      expect(page).to have_css('[data-testid="privileged-dashboard"]')
    end

    it 'renders the accordion with searchable sections' do
      expect(page).to have_css('#dashboard-accordion')
      expect(page).to have_css('details', minimum: 1)
    end

    it 'shows the first section open by default' do
      expect(page).to have_css('details[open]', count: 1)
    end
  end

  describe 'navigation' do
    it 'does not show the Admin Dashboard button' do
      expect(page).not_to have_link('Admin Dashboard')
    end

    it 'does not show the Manager Dashboard button' do
      expect(page).not_to have_link('Manager Dashboard')
    end
  end

  describe 'dashboard sections' do
    it 'renders expected section IDs' do
      %w[traffic registrations subscriptions engagement groups check_ins charters].each do |id|
        expect(page).to have_css("details##{id}")
      end
    end
  end

  describe 'group metrics section' do
    before do
      owner = create(:user, :customer, :tutorial_completed)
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
        expect(page).to have_css('[data-testid="group-size-row"]', minimum: 1)
      end
    end
  end

  describe 'check-in metrics section' do
    before do
      customer = create(:user, :customer, :tutorial_completed)
      create(:check_in, :text, user: customer)
      create(:check_in, :video, user: customer)
      create(:check_in, :video, user: customer)
      create(:check_in, :photo, user: customer)

      visit dashboard_manager_path
      find('summary', text: 'Check-ins').click
    end

    it 'displays the total check-ins card' do
      within('details#check_ins') do
        expect(page).to have_css('[data-testid="check-in-stats"]')
        expect(page).to have_css('[data-testid="check-in-type-row"]', minimum: 1)
      end
    end

    it 'displays the check-ins by timeframe card' do
      within('details#check_ins') do
        expect(page).to have_css('[data-testid="check-in-week-row"]', minimum: 1)
        expect(page).to have_css('[data-testid="check-in-month-row"]', minimum: 1)
      end
    end

    it 'displays the check-in date filter form' do
      within('details#check_ins') do
        expect(page).to have_field('check_in_start_date')
        expect(page).to have_field('check_in_end_date')
        expect(page).to have_button('Filter')
      end
    end

    it 'displays the average per group section' do
      within('details#check_ins') do
        expect(page).to have_content('Average per Group')
        expect(page).to have_content('Active Check-Ins')
        expect(page).to have_content('Flagged Check-Ins')
      end
    end
  end

  describe 'charter metrics section' do
    before do
      create(:charter, reset: false, created_at: 1.week.ago)
      create(:charter, reset: true, created_at: 2.days.ago)
      create(:charter, reset: true, created_at: 1.day.ago)
      visit dashboard_manager_path
      find('[data-testid="accordion-summary-charters"]').click
    end

    it 'displays the charter date filter form' do
      within('details#charters') do
        expect(page).to have_field('charter_start_date')
        expect(page).to have_field('charter_end_date')
        expect(page).to have_button('Filter')
      end
    end

    it 'displays the total charters card with correct count' do
      within('details#charters') do
        expect(page).to have_css('[data-testid="total-charters-count"]', text: '3')
      end
    end

    it 'displays the total reset charters card with correct count' do
      within('details#charters') do
        expect(page).to have_css('[data-testid="total-reset-charters-count"]', text: '2')
      end
    end

    it 'displays the total standard charters card with correct count' do
      within('details#charters') do
        expect(page).to have_css('[data-testid="total-standard-charters-count"]', text: '1')
      end
    end

    it 'displays the charters over time chart tabs' do
      within('details#charters') do
        expect(page).to have_css('[data-testid="charter-time-tabs"]')
        expect(page).to have_css('[data-testid="charter-weekly-tab"]')
        expect(page).to have_css('[data-testid="charter-monthly-tab"]')
      end
    end

    it 'displays the reset charters over time chart tabs' do
      within('details#charters') do
        expect(page).to have_css('[data-testid="reset-charter-time-tabs"]')
        expect(page).to have_css('[data-testid="reset-weekly-tab"]')
        expect(page).to have_css('[data-testid="reset-monthly-tab"]')
      end
    end

    it 'displays the standard charters over time chart tabs' do
      within('details#charters') do
        expect(page).to have_css('[data-testid="standard-charter-time-tabs"]')
        expect(page).to have_css('[data-testid="standard-weekly-tab"]')
        expect(page).to have_css('[data-testid="standard-monthly-tab"]')
      end
    end
  end

  describe 'reset charter completion metrics section' do
    before do
      create(:charter, reset: true, completed_at: nil, created_at: 5.days.ago)
      create(:charter, reset: true, completed_at: nil, created_at: 3.days.ago)
      create(:charter, reset: true, completed_at: 1.day.ago, created_at: 4.days.ago)
      visit dashboard_manager_path
      find('[data-testid="accordion-summary-charters"]').click
    end

    it 'displays the incomplete reset charters count' do
      within('details#charters') do
        expect(page).to have_css('[data-testid="incomplete-reset-charters-count"]', text: '2')
      end
    end

    it 'displays the completed reset charters count' do
      within('details#charters') do
        expect(page).to have_css('[data-testid="completed-reset-charters-count"]', text: '1')
      end
    end
  end

  describe 'when logged in as admin' do
    let(:admin) { create(:user, :admin, :tutorial_completed) }

    before do
      logout(:user)
      login_as(admin, scope: :user)
      visit dashboard_manager_path
    end

    describe 'navigation' do
      it 'shows the Admin Dashboard button' do
        expect(page).to have_link('Admin Dashboard')
      end

      it 'does not show the Manager Dashboard button' do
        expect(page).not_to have_link('Manager Dashboard')
      end
    end
  end
end
