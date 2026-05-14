# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Goal Toggle Progress Bar Update', :js do
  let(:customer) { create(:user, :customer, :tutorial_completed) }

  before { login_as(customer, scope: :user) }

  describe 'solo charter show page' do
    let!(:charter) { create(:charter, :solo, :with_goals, user: customer, goals_count: 4) }

    before { visit dashboard_customer_charter_path(charter) }

    it 'updates progress bar when checking a goal' do
      expect(page).to have_css('[data-testid="progress-text"]', text: /0.*4/)

      first('[data-testid="goal-item"]').click_button

      expect(page).to have_css('[data-testid="progress-text"]', text: /1.*4/)
      expect(page).to have_css('[data-testid="progress-bar"][aria-valuenow="25"]')
    end

    it 'updates progress bar when unchecking a goal' do
      charter.goals.first.update!(status: true)
      visit dashboard_customer_charter_path(charter)

      expect(page).to have_css('[data-testid="progress-text"]', text: /1.*4/)

      first('[data-testid="goal-item"]').click_button

      expect(page).to have_css('[data-testid="progress-text"]', text: /0.*4/)
    end

    # rubocop:disable RSpec/MultipleExpectations
    it 'updates progress text and percentage correctly for multiple goals' do
      first('[data-testid="goal-item"]').click_button
      expect(page).to have_css('[data-testid="progress-text"]', text: /1.*4/)
      expect(page).to have_css('[data-testid="progress-bar"][aria-valuenow="25"]')

      all('[data-testid="goal-item"]')[1].click_button
      expect(page).to have_css('[data-testid="progress-text"]', text: /2.*4/)
      expect(page).to have_css('[data-testid="progress-bar"][aria-valuenow="50"]')

      all('[data-testid="goal-item"]')[2].click_button
      expect(page).to have_css('[data-testid="progress-text"]', text: /3.*4/)
      expect(page).to have_css('[data-testid="progress-bar"][aria-valuenow="75"]')
    end
    # rubocop:enable RSpec/MultipleExpectations
  end

  describe 'group charter show page' do
    let(:group) { create(:group) }

    before do
      create(:charter, :with_goals, group: group, goals_count: 2)
      group.members << customer
      visit dashboard_customer_group_group_charter_path(group)
    end

    it 'updates progress bar when checking a group goal' do
      expect(page).to have_css('[data-testid="progress-text"]', text: /0.*2/)

      first('[data-testid="goal-item"]').click_button

      expect(page).to have_css('[data-testid="progress-text"]', text: /1.*2/)
      expect(page).to have_css('[data-testid="progress-bar"][aria-valuenow="50"]')
    end
  end

  describe 'group show page' do
    let(:group) { create(:group) }

    before do
      create(:charter, :with_goals, group: group, goals_count: 3)
      group.members << customer
      visit dashboard_customer_group_path(group)
    end

    it 'displays initial progress on the group page' do
      expect(page).to have_css('[data-testid="progress-text"]', text: /0.*3/)
    end
  end

  describe 'goal focus toggle on group charter' do
    let(:group) { create(:group) }
    let!(:charter) { create(:charter, :with_goals, group: group, goals_count: 3) }

    before do
      login_as(customer, scope: :user)
      group.members << customer
    end

    it 'shows star buttons on each goal' do
      visit dashboard_customer_group_group_charter_path(group)
      expect(page).to have_css('[data-testid="goal-star-unfilled"]', count: 3)
    end

    it 'shows focused goals in the priority section' do
      membership = group.group_memberships.find_by(user: customer)
      goal = charter.goals.first
      membership.toggle_goal_focus!(goal.id)

      visit dashboard_customer_group_group_charter_path(group)

      expect(page).to have_css('[data-testid="goal-star-filled"]', count: 1)
      expect(page).to have_css('[data-testid="goal-star-unfilled"]', count: 2)
      expect(page).to have_content('My Priority Goals')
    end

    it 'shows all goals in other section when none are focused' do
      visit dashboard_customer_group_group_charter_path(group)

      expect(page).to have_content('My Priority Goals')
      expect(page).to have_content('No priority goals selected')
      expect(page).to have_css('[data-testid="goal-item"]', count: 3)
      expect(page).to have_content('Other Goals')
    end
  end
end
