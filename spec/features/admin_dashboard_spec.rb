require 'rails_helper'

RSpec.describe 'Admin Dashboard', type: :feature, js: true do
  # Note: Authorization is tested in request specs (spec/requests/dashboard/admin_spec.rb).
  # These tests verify the dashboard structure and content.

  let(:admin) { create(:user, :admin) }

  before do
    login_as(admin, scope: :user)
    visit dashboard_admin_path
  end

  describe 'page structure' do
    it 'displays the admin dashboard heading' do
      expect(page).to have_content('Admin Dashboard')
    end

    it 'displays the dashboard description' do
      expect(page).to have_content('Manage users, registrations, questions, and reviews')
    end
  end

  describe 'users section' do
    it 'displays the users card' do
      within('.admin-dashboard') do
        expect(page).to have_content('Users')
      end
    end

    it 'shows the current user in the list' do
      within('.admin-dashboard') do
        expect(page).to have_content(admin.email)
      end
    end

    it 'shows the user role badge' do
      within('.admin-dashboard') do
        expect(page).to have_content('Admin')
      end
    end

    it 'displays the add user button' do
      expect(page).to have_link('Add User')
    end
  end

  describe 'registrations section' do
    it 'displays the registrations card' do
      within('.admin-dashboard') do
        expect(page).to have_content('Registrations')
      end
    end

    it 'shows empty state message' do
      within('.admin-dashboard') do
        expect(page).to have_content('No current registered interest yet')
      end
    end

    it 'displays placeholder text' do
      expect(page).to have_content('Interest will be listed here')
    end
  end

  describe 'questions section' do
    it 'displays the questions card' do
      within('.admin-dashboard') do
        expect(page).to have_content('FAQ Management')
      end
    end

    it 'displays placeholder text' do
      expect(page).to have_content('Questions submitted by users will appear here for review')
    end
  end

  describe 'reviews section' do
    it 'displays the reviews card' do
      within('.admin-dashboard') do
        expect(page).to have_content('Reviews')
      end
    end

    it 'displays placeholder text' do
      expect(page).to have_content('Customer reviews will appear here')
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
  describe 'journey viewer' do
    let!(:interest) { create(:interest) }

    it 'allows admin to view journey for an interest' do
      visit dashboard_admin_path

      # Admin dashboard must include a "View Journey" link
      click_link 'View Journey', match: :first

      expect(page).to have_content('Page Journey')
      expect(page).to have_content(interest.email)
    end
  end
end
