# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Goal Toggle Progress Bar Update', :js do
  let(:customer) { create(:user, :customer) }

  before { login_as(customer, scope: :user) }

  describe 'solo charter show page' do
    let!(:charter) { create(:charter, :solo, :with_goals, user: customer, goals_count: 4) }

    before { visit dashboard_customer_charter_path(charter) }

    it 'updates progress bar when checking a goal' do
      expect(page).to have_content('0/4 goals completed')

      first('.goal-item').click_button

      expect(page).to have_content('1/4 goals completed')
      expect(page).to have_css(".progress-bar[aria-valuenow='25']")
    end

    it 'updates progress bar when unchecking a goal' do
      charter.goals.first.update!(status: true)
      visit dashboard_customer_charter_path(charter)

      expect(page).to have_content('1/4 goals completed')

      first('.goal-item').click_button

      expect(page).to have_content('0/4 goals completed')
    end

    # rubocop:disable RSpec/MultipleExpectations
    it 'updates progress text and percentage correctly for multiple goals' do
      first('.goal-item').click_button
      expect(page).to have_content('1/4 goals completed')
      expect(page).to have_css(".progress-bar[aria-valuenow='25']")

      all('.goal-item')[1].click_button
      expect(page).to have_content('2/4 goals completed')
      expect(page).to have_css(".progress-bar[aria-valuenow='50']")

      all('.goal-item')[2].click_button
      expect(page).to have_content('3/4 goals completed')
      expect(page).to have_css(".progress-bar[aria-valuenow='75']")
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
      expect(page).to have_content('0/2 goals completed')

      first('.goal-item').click_button

      expect(page).to have_content('1/2 goals completed')
      expect(page).to have_css(".progress-bar[aria-valuenow='50']")
    end
  end

  describe 'group show page' do
    let(:group) { create(:group) }

    before do
      create(:charter, :with_goals, group: group, goals_count: 3)
      group.members << customer
      visit dashboard_customer_group_path(group)
    end

    it 'displays updated progress on the group page after visiting the charter' do
      expect(page).to have_content('0/3 goals completed')
    end
  end
end
