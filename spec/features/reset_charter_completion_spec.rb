# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Reset Charter Completion' do
  let(:customer) { create(:user, :customer, name: 'Test User') }

  before { login_as(customer, scope: :user) }

  describe 'reset in progress banner' do
    # rubocop:disable RSpec/LetSetup
    let!(:original_charter) { create(:charter, :solo, user: customer) }
    # rubocop:enable RSpec/LetSetup
    let!(:reset_charter) { create(:charter, :solo, :reset, user: customer) }

    it 'shows the reset banner on the dashboard when reset charter is active' do
      visit dashboard_customer_path
      expect(page).to have_css('[data-testid="reset-in-progress-banner"]')
    end

    it 'shows the reset banner on the charter show page' do
      visit dashboard_customer_charter_path(reset_charter)
      expect(page).to have_css('[data-testid="reset-in-progress-banner"]')
    end

    it 'does not show the reset banner after reset is completed' do
      reset_charter.goals << create(:goal, owner: reset_charter, status: true)
      reset_charter.update!(completed_at: Time.current)
      visit dashboard_customer_path
      expect(page).not_to have_css('[data-testid="reset-in-progress-banner"]')
    end
  end

  describe 'completing all reset goals' do
    let!(:original_charter) { create(:charter, :solo, user: customer) }
    let!(:reset_charter) { create(:charter, :solo, :reset, :with_goals, user: customer, goals_count: 1) }

    def toggle_goal(charter, goal)
      visit dashboard_customer_charter_path(charter)
      within("#goal_#{goal.id}") do
        find('button[type="submit"]').click
      end
    end

    it 'redirects to dashboard with celebration popup when last goal is completed' do
      goal = reset_charter.goals.first
      toggle_goal(reset_charter, goal)
      expect(page).to have_css('[data-testid="reset-celebration-modal"]')
      expect(page).to have_content('You Did It!')
      expect(page).to have_content(original_charter.name)
    end

    it 'shows check-ins for the reset charter in the celebration popup' do
      goal = reset_charter.goals.first
      check_in = create(:check_in, :text, user: customer, title: 'Reset Check-in')
      create(:check_in_goal, check_in: check_in, goal: goal)

      toggle_goal(reset_charter, goal)
      expect(page).to have_css('[data-testid="reset-celebration-modal"]')
      expect(page).to have_content('Reset Check-in')
    end

    it 'does not show celebration popup on subsequent visits' do
      goal = reset_charter.goals.first
      toggle_goal(reset_charter, goal)
      expect(page).to have_css('[data-testid="reset-celebration-modal"]')

      visit dashboard_customer_path
      expect(page).not_to have_css('[data-testid="reset-celebration-modal"]')
    end

    it 'makes the original charter active after reset completion' do
      goal = reset_charter.goals.first
      toggle_goal(reset_charter, goal)
      expect(customer.reload.active_charter).to eq(original_charter)
    end
  end

  describe 'view resets button' do
    # rubocop:disable RSpec/LetSetup
    let!(:original_charter) { create(:charter, :solo, user: customer) }
    # rubocop:enable RSpec/LetSetup

    it 'does not show View Resets button when no completed resets exist' do
      visit dashboard_customer_path
      expect(page).not_to have_css('[data-testid="view-resets-link"]')
    end

    it 'shows View Resets button when completed resets exist' do
      create(:charter, :solo, :reset, user: customer, completed_at: Time.current)
      visit dashboard_customer_path
      expect(page).to have_css('[data-testid="view-resets-link"]')
    end

    it 'navigates to the reset history page when clicked' do
      create(:charter, :solo, :reset, user: customer, completed_at: Time.current)
      visit dashboard_customer_path
      click_link 'View Resets'
      expect(page).to have_content('Reset History')
    end
  end

  describe 'reset history page' do
    let!(:completed_reset) do
      create(:charter, :solo, :reset, user: customer, completed_at: Time.current, name: "Test User's Charter")
    end

    before do
      create(:goal, owner: completed_reset, status: true, title: 'Completed Goal')
    end

    it 'displays the completed reset charter' do
      visit dashboard_customer_reset_charters_path
      expect(page).to have_content(completed_reset.name)
    end

    it 'displays the completion timestamp' do
      visit dashboard_customer_reset_charters_path
      expect(page).to have_content('Completed')
    end

    it 'allows viewing goals for a completed reset' do
      visit dashboard_customer_reset_charters_path
      click_link 'View Goals'
      expect(page).to have_content('Completed Goal')
    end

    it 'allows viewing check-ins for a completed reset' do
      goal = completed_reset.goals.first
      check_in = create(:check_in, :text, user: customer, title: 'Reset Check-in')
      create(:check_in_goal, check_in: check_in, goal: goal)

      visit dashboard_customer_reset_charters_path
      click_link 'View Check-ins'
      expect(page).to have_content('Reset Check-in')
    end
  end

  describe 'skip reset' do
    let!(:original_charter) { create(:charter, :solo, user: customer) }
    let!(:reset_charter) { create(:charter, :solo, :reset, user: customer) }

    before do
      customer.update!(reset_flag: true)
    end

    it 'shows the skip button on the reset charter show page' do
      visit dashboard_customer_charter_path(reset_charter)
      expect(page).to have_css('[data-testid="reset-in-progress-banner"]')
      expect(page).to have_content('Skip reset')
    end

    it 'does not show the skip button on a completed reset charter' do
      reset_charter.update!(completed_at: Time.current)
      visit dashboard_customer_charter_path(reset_charter)
      expect(page).not_to have_content('Skip reset')
    end

    it 'does not show the skip button on a normal charter' do
      visit dashboard_customer_charter_path(original_charter)
      expect(page).not_to have_content('Skip reset')
    end

    it 'skips reset and returns to dashboard with original charter' do
      visit dashboard_customer_charter_path(reset_charter)
      click_button 'Skip reset'
      expect(page).to have_content('Welcome back')
      expect(page).to have_content(original_charter.name)
    end

    it 'removes the reset charter from the database' do
      visit dashboard_customer_charter_path(reset_charter)
      click_button 'Skip reset'
      expect(Charter.exists?(reset_charter.id)).to be false
    end
  end
end
