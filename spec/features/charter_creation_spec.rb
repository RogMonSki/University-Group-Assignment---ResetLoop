# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Charter and Group Creation' do
  let(:customer) { create(:user, :customer, name: 'Test User') }

  before { login_as(customer, scope: :user) }

  describe 'customer dashboard buttons' do
    it 'shows Create Charter button when user has no solo charter' do
      visit dashboard_customer_path
      expect(page).to have_link('Create Charter')
      expect(page).to have_content('Create goals here')
    end

    it 'does not show Create Charter when solo charter exists' do
      create(:charter, :solo, user: customer)
      visit dashboard_customer_path
      expect(page).not_to have_link('Create Charter')
    end

    it 'shows Create Group button when user has no groups' do
      visit dashboard_customer_path
      expect(page).to have_link('Create Group')
    end

    it 'shows My Groups button when user belongs to a group' do
      create(:group, owner: customer)
      visit dashboard_customer_path
      expect(page).to have_link('My Groups')
      expect(page).not_to have_link('Create Group')
    end
  end

  describe 'creating a solo charter' do
    before { visit new_dashboard_customer_charter_path }

    it 'shows no charter type selector' do
      expect(page).not_to have_content('Solo Charter')
      expect(page).not_to have_content('Group Charter')
    end

    it 'starts with at least one goal field' do
      expect(page).to have_css('.goal-fields', minimum: 1)
    end

    it 'displays Add Goal button' do
      expect(page).to have_button('Add Goal')
    end

    it 'successfully creates a solo charter with goals' do
      within(first('.goal-fields')) do
        fill_in 'Goal Title', with: 'Learn Ruby on Rails'
        fill_in 'Description (optional)', with: 'Complete tutorials'
      end

      click_button 'Create Charter'

      expect(page).to have_content('Charter created successfully')
      expect(Charter.last.name).to eq("Test User's Charter")
      expect(Charter.last.solo).to be true
    end
  end

  describe 'creating a group' do
    before { visit new_dashboard_customer_group_path }

    it 'shows group name field' do
      expect(page).to have_field('Group Name')
    end

    it 'successfully creates a group' do
      fill_in 'Group Name', with: 'Study Squad'
      click_button 'Create Group'

      expect(page).to have_content('Group created successfully')
      expect(Core::Group.last.name).to eq('Study Squad')
      expect(Core::Group.last.owner).to eq(customer)
    end

    it 'shows the group dashboard after creation' do
      fill_in 'Group Name', with: 'My Team'
      click_button 'Create Group'

      expect(page).to have_content('My Team')
      expect(page).to have_link('Create Group Charter')
    end
  end

  describe 'creating a group charter' do
    let!(:group) { create(:group, owner: customer) }

    before { visit dashboard_customer_group_path(group) }

    it 'shows Create Group Charter button for the leader' do
      expect(page).to have_link('Create Group Charter')
    end

    it 'navigates to group charter creation' do
      click_link 'Create Group Charter'
      expect(page).to have_content('Create Group Charter')
    end

    it 'successfully creates a group charter' do
      click_link 'Create Group Charter'
      fill_in 'Charter Name', with: 'Q2 Goals'

      within(first('.goal-fields')) do
        fill_in 'Goal Title', with: 'Team goal 1'
      end

      click_button 'Create Charter'

      expect(page).to have_content('Group charter created successfully')
      expect(Charter.last.name).to eq('Q2 Goals')
      expect(Charter.last.solo).to be false
      expect(Charter.last.group).to eq(group)
    end
  end

  describe 'dynamic goals management', :js do
    before { visit new_dashboard_customer_charter_path }

    it 'adds a new goal field when clicking Add Goal' do
      initial_count = all('.goal-fields').count
      click_button 'Add Goal'
      expect(all('.goal-fields').count).to eq(initial_count + 1)
    end

    it 'updates goal count badge when adding goals' do
      click_button 'Add Goal'
      expect(page).to have_css('[data-charter-form-target="goalCount"]', text: '2')
    end

    it 'removes a goal field when clicking Remove' do
      click_button 'Add Goal'
      expect(all('.goal-fields').count).to eq(2)

      within(all('.goal-fields').last) do
        click_button 'Remove'
      end

      expect(all('.goal-fields').count).to eq(1)
    end
  end

  describe 'invite link flow' do
    let!(:group) { create(:group, owner: customer) }
    let(:other_user) { create(:user, :customer, name: 'Joining User') }

    it 'joins a group via invite link when already logged in' do
      login_as(other_user, scope: :user)
      visit join_dashboard_customer_groups_path(token: group.invite_token)

      expect(page).to have_content("You have joined #{group.name}")
      expect(group.reload.members).to include(other_user)
    end

    it 'shows the group dashboard after joining' do
      login_as(other_user, scope: :user)
      visit join_dashboard_customer_groups_path(token: group.invite_token)

      expect(page).to have_content(group.name)
    end

    it 'shows alert for invalid invite token' do
      visit join_dashboard_customer_groups_path(token: 'invalid-token')
      expect(page).to have_content('Invalid or expired invite link')
    end
  end

  describe 'solo charter on dashboard' do
    it 'shows solo charter card when one exists' do
      charter = create(:charter, :solo, :with_goals, user: customer, goals_count: 3)
      visit dashboard_customer_path
      expect(page).to have_content(charter.name)
      expect(page).to have_link('View Details')
    end

    it 'does not show solo charter card when none exists' do
      visit dashboard_customer_path
      expect(page).not_to have_link('View Details')
    end
  end
end
