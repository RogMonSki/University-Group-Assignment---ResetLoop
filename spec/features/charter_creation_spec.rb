# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Charter Creation', :js do
  let(:customer) { create(:user, :customer, name: 'Test User') }

  before do
    login_as(customer, scope: :user)
  end

  describe 'accessing charter creation from dashboard' do
    it 'displays Create Charter button on customer dashboard' do
      visit dashboard_customer_path
      expect(page).to have_link('Create Charter')
    end

    it 'navigates to charter form when clicking Create Charter' do
      visit dashboard_customer_path
      click_link 'Create Charter'
      expect(page).to have_content('Create Your Charter')
    end
  end

  describe 'charter form elements' do
    before { visit new_dashboard_charter_path }

    it 'displays charter type selection' do
      expect(page).to have_content('Solo Charter')
      expect(page).to have_content('Group Charter')
    end

    it 'starts with at least one goal field' do
      expect(page).to have_css('.goal-fields', minimum: 1)
    end

    it 'displays Add Goal button' do
      expect(page).to have_button('Add Goal')
    end
  end

  describe 'charter type toggle', :js do
    before { visit new_dashboard_charter_path }

    it 'hides group name field by default (solo selected)' do
      # Solo is checked by default, so group name should be hidden
      expect(page).to have_css('[data-charter-form-target="groupNameField"]', visible: :hidden)
    end

    it 'shows group name field when Group Charter is selected' do
      choose 'Group Charter'
      expect(page).to have_css('[data-charter-form-target="groupNameField"]', visible: :visible)
    end

    it 'hides group name field when switching back to Solo Charter' do
      choose 'Group Charter'
      expect(page).to have_css('[data-charter-form-target="groupNameField"]', visible: :visible)

      choose 'Solo Charter'
      expect(page).to have_css('[data-charter-form-target="groupNameField"]', visible: :hidden)
    end
  end

  describe 'dynamic goals management', :js do
    before { visit new_dashboard_charter_path }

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

    it 'does not show Remove button on first goal' do
      within(first('.goal-fields')) do
        expect(page).not_to have_button('Remove')
      end
    end
  end

  describe 'creating a solo charter', :js do
    before { visit new_dashboard_charter_path }

    it 'successfully creates a solo charter with goals' do
      choose 'Solo Charter'

      within(first('.goal-fields')) do
        fill_in 'Goal Title', with: 'Learn Ruby on Rails'
        fill_in 'Description (optional)', with: 'Complete tutorials'
      end

      click_button 'Add Goal'

      # For dynamically added fields, use CSS selector instead of label
      within(all('.goal-fields').last) do
        find('input[name*="[title]"]').set('Build a side project')
      end

      click_button 'Create Charter'

      expect(page).to have_content('Charter created successfully')
      expect(Group.last.group_goals.count).to eq(2)
      expect(Group.last.name).to eq("Test User's Charter")
    end
  end

  describe 'creating a group charter', :js do
    before { visit new_dashboard_charter_path }

    it 'successfully creates a group charter with name and goals' do
      choose 'Group Charter'

      # Wait for the field to become visible
      expect(page).to have_css('[data-charter-form-target="groupNameField"]', visible: :visible)

      # Use CSS selector for better reliability
      find('[data-charter-form-target="groupNameField"] input').set('Study Group Charter')

      within(first('.goal-fields')) do
        fill_in 'Goal Title', with: 'Weekly study sessions'
      end

      click_button 'Create Charter'

      expect(page).to have_content('Charter created successfully')
      charter = Group.last
      expect(charter.name).to eq('Study Group Charter')
    end
  end

  describe 'solo charter limit', :js do
    before do
      create(:group, :solo_charter, :charter, owner: customer)
    end

    it 'shows warning when user already has a solo charter' do
      visit new_dashboard_charter_path
      expect(page).to have_content('You already have a solo charter')
    end

    it 'disables solo charter radio button' do
      visit new_dashboard_charter_path
      expect(page).to have_field('charter_type_solo', disabled: true)
    end

    it 'pre-selects group charter type' do
      visit new_dashboard_charter_path
      expect(page).to have_checked_field('charter_type_group')
    end

    it 'still allows creating a group charter' do
      visit new_dashboard_charter_path

      find('[data-charter-form-target="groupNameField"] input').set('New Group')

      within(first('.goal-fields')) do
        fill_in 'Goal Title', with: 'Group goal'
      end

      click_button 'Create Charter'
      expect(page).to have_content('Charter created successfully')
    end
  end

  describe 'dashboard charter display' do
    it 'shows solo charter card on dashboard when one exists' do
      charter = create(:group, :solo_charter, :charter, owner: customer, goals_count: 3)
      visit dashboard_customer_path
      expect(page).to have_content(charter.display_name)
      expect(page).to have_link('View Details')
    end

    it 'does not show solo charter card when none exists' do
      visit dashboard_customer_path
      expect(page).not_to have_content('View Details')
    end

    it 'shows View Group Charters button when group charters exist' do
      create(:group, owner: customer, name: 'Study Group')
      visit dashboard_customer_path
      expect(page).to have_link('View Group Charters')
    end

    it 'does not show View Group Charters button when no group charters exist' do
      visit dashboard_customer_path
      expect(page).not_to have_link('View Group Charters')
    end
  end

  describe 'form navigation' do
    before { visit new_dashboard_charter_path }

    it 'can cancel and return to customer dashboard' do
      click_link 'Cancel'
      expect(page).to have_current_path(dashboard_customer_path)
    end
  end
end
