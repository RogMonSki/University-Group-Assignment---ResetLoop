# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Admin Dashboard', :js do
  let(:admin) { create(:user, :admin) }

  before do
    login_as(admin, scope: :user)
    visit dashboard_admin_path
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
      expect(page).to have_css('summary', minimum: 1)
    end

    it 'shows the first section open by default' do
      expect(page).to have_css('details[open]', count: 1)
    end
  end

  describe 'users section' do
    it 'displays a users card' do
      within('details#users') do
        expect(page).to have_css('.bi-people-fill')
        expect(page).to have_css('.list-group')
      end
    end

    it 'shows the current user in the list' do
      within('details#users') do
        expect(page).to have_content(admin.email)
      end
    end

    it 'shows user role badges' do
      within('details#users') do
        expect(page).to have_css('.badge')
      end
    end

    it 'displays the add user button' do
      expect(page).to have_link('Add User')
    end
  end

  describe 'content section' do
    before do
      find('summary', text: 'Content').click
    end

    it 'opens the content section' do
      expect(page).to have_css('details#content[open]')
      expect(page).to have_css('details[open]', count: 1)
    end

    it 'displays the FAQ management card' do
      within('details#content') do
        expect(page).to have_css('.bi-question-circle-fill')
      end
    end

    it 'displays the reviews card' do
      within('details#content') do
        expect(page).to have_css('.bi-chat-square-text')
      end
    end
  end

  describe 'registrations section' do
    before do
      find('summary', text: 'Registrations').click
    end

    it 'displays a registrations card with icon' do
      within('details#registrations') do
        expect(page).to have_css('.bi-person-plus-fill')
      end
    end

    it 'shows an empty state when no interests exist' do
      within('details#registrations') do
        expect(page).to have_css('.card')
      end
    end
  end

  describe 'groups section' do
    before do
      find('summary', text: 'Groups').click
    end

    it 'displays a groups card with table' do
      within('details#groups') do
        expect(page).to have_css('.bi-people-fill')
        expect(page).to have_css('table')
      end
    end

    context 'with existing groups' do
      before do
        create(:group, name: 'Alpha Squad', owner: admin)
        create(:group, name: 'Beta Crew', owner: admin)
        visit dashboard_admin_path
        find('summary', text: 'Groups').click
      end

      it 'displays all groups' do
        expect(page).to have_content('Alpha Squad')
        expect(page).to have_content('Beta Crew')
      end

      it 'shows the correct group count' do
        expect(page).to have_css('.badge.bg-primary.rounded-pill', text: '2')
      end

      it 'displays delete buttons for each group' do
        within('details#groups') do
          expect(page).to have_button('Delete', count: 2)
        end
      end

      it 'displays View Members buttons for each group' do
        within('details#groups') do
          expect(page).to have_button('View Members', count: 2)
        end
      end

      it 'opens the members modal when View Members is clicked' do
        click_button('View Members', match: :first)
        expect(page).to have_css('#group-members-modal.show')
      end
    end
  end

  describe 'with multiple users' do
    let!(:customer) { create(:user, :customer) }
    let!(:manager) { create(:user, :manager) }

    before do
      visit dashboard_admin_path
    end

    it 'displays all users in the users section' do
      within('details#users') do
        expect(page).to have_content(admin.email)
        expect(page).to have_content(customer.email)
        expect(page).to have_content(manager.email)
      end
    end

    it 'shows correct user count' do
      expect(page).to have_css('.badge.bg-primary', text: '3')
    end
  end

  describe 'ban functionality' do
    before do
      create(:user, :customer)
      visit dashboard_admin_path
    end

    it 'displays ban button for each user' do
      expect(page).to have_css('button[title="Ban"]', minimum: 1)
    end

    it 'displays ban icon for unbanned user' do
      expect(page).to have_css('i.bi-lock')
    end

    context 'with a banned user' do
      before do
        create(:user, :customer, :banned)
        visit dashboard_admin_path
      end

      it 'displays Banned badge' do
        expect(page).to have_css('.badge.bg-dark', text: 'Banned')
      end

      it 'displays unban button for banned user' do
        expect(page).to have_css('button[title="Unban"]')
      end

      it 'displays unlock icon for banned user' do
        expect(page).to have_css('i.bi-unlock')
      end
    end
  end

  describe 'banned user login' do
    let!(:banned_user) { create(:user, :customer, :banned) }

    before do
      logout(:user)
    end

    it 'prevents banned user from logging in' do
      visit new_user_session_path
      fill_in 'Email', with: banned_user.email
      fill_in 'Password', with: 'password12345'
      click_button 'Log in'

      expect(page).to have_content('Your account has been banned.')
    end
  end
end
