# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Tutorial', :js do
  describe 'tutorial backdrop' do
    it 'shows the backdrop immediately when a new customer visits the dashboard' do
      user = create(:user, :customer)
      login_as(user, scope: :user)
      visit dashboard_path
      expect(page).to have_css('#tutorial-tooltip', wait: 10)
      expect(page).to have_css('#tutorial-backdrop')
    end

    it 'does not show tutorial for users who completed it' do
      user = create(:user, :customer, :tutorial_completed)
      login_as(user, scope: :user)
      visit dashboard_path
      expect(page).not_to have_css('#tutorial-backdrop', wait: 5)
      expect(page).not_to have_css('#tutorial-tooltip', wait: 5)
    end

    it 'does not show tutorial for admin users' do
      user = create(:user, :admin)
      login_as(user, scope: :user)
      visit dashboard_path
      expect(page).not_to have_css('#tutorial-backdrop', wait: 5)
      expect(page).not_to have_css('#tutorial-tooltip', wait: 5)
    end

    it 'does not show tutorial for manager users' do
      user = create(:user, :manager)
      login_as(user, scope: :user)
      visit dashboard_path
      expect(page).not_to have_css('#tutorial-backdrop', wait: 5)
      expect(page).not_to have_css('#tutorial-tooltip', wait: 5)
    end

    it 'removes backdrop when tutorial is finished' do
      user = create(:user, :customer)
      login_as(user, scope: :user)
      visit dashboard_path
      expect(page).to have_css('#tutorial-tooltip', wait: 10)
      expect(page).to have_css('#tutorial-backdrop')

      page.send_keys(:escape)

      expect(page).not_to have_css('#tutorial-backdrop', wait: 5)
      expect(page).not_to have_css('#tutorial-tooltip', wait: 5)
    end
  end
end
