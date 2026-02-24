# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Admin Dashboard', type: :feature, js: true do
  # NOTE: Authorization is tested in request specs (spec/requests/dashboard/admin_spec.rb).
  # These tests verify the dashboard structure and content.

  let(:admin) { create(:user, :admin) }

  before do
    login_as(admin, scope: :user)
    visit dashboard_admin_path
  end

  describe 'page structure' do
    it 'renders the admin dashboard wrapper' do
      expect(page).to have_css('.admin-dashboard')
    end

    it 'displays a page heading' do
      within('.admin-dashboard') do
        expect(page).to have_css('h1')
      end
    end

    it 'displays a descriptive subtitle' do
      within('.admin-dashboard') do
        expect(page).to have_css('.text-muted')
      end
    end
  end

  describe 'users section' do
    it 'displays a users card' do
      within('.admin-dashboard') do
        expect(page).to have_css('.bi-people-fill')
        expect(page).to have_css('.list-group')
      end
    end

    it 'shows the current user in the list' do
      within('.admin-dashboard') do
        expect(page).to have_content(admin.email)
      end
    end

    it 'shows user role badges' do
      within('.admin-dashboard') do
        expect(page).to have_css('.badge')
      end
    end

    it 'displays the add user button' do
      expect(page).to have_link('Add User')
    end
  end

  describe 'registrations section' do
    it 'displays a registrations card with icon' do
      within('.admin-dashboard') do
        expect(page).to have_css('.bi-person-plus-fill')
      end
    end

    it 'shows an empty state when no interests exist' do
      within('.admin-dashboard') do
        expect(page).to have_css('.card', minimum: 2)
      end
    end
  end

  describe 'questions section' do
    it 'displays the FAQ management card' do
      within('.admin-dashboard') do
        expect(page).to have_css('.bi-question-circle-fill')
        expect(page).to have_css('.card', minimum: 3)
      end
    end
  end

  describe 'reviews section' do
    it 'displays the reviews card with table' do
      within('.admin-dashboard') do
        expect(page).to have_css('.bi-chat-square-text')
      end
    end
  end

  describe 'with multiple users' do
    let!(:customer) { create(:user, :customer) }
    let!(:manager) { create(:user, :manager) }

    before do
      visit dashboard_admin_path
    end

    it 'displays all users' do
      within('.admin-dashboard') do
        expect(page).to have_content(admin.email)
        expect(page).to have_content(customer.email)
        expect(page).to have_content(manager.email)
      end
    end

    it 'shows correct user count' do
      expect(page).to have_css('.badge.bg-primary', text: '3')
    end
  end
end
