# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Dashboard::Charters' do
  include Devise::Test::IntegrationHelpers

  describe 'GET /dashboard/charter/new' do
    context 'when not logged in' do
      it 'redirects to login page' do
        get new_dashboard_charter_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'returns a successful response' do
        get new_dashboard_charter_path
        expect(response).to have_http_status(:success)
      end

      it 'renders the new charter form' do
        get new_dashboard_charter_path
        expect(response.body).to include('Create Your Charter')
      end

      it 'displays charter type selection' do
        get new_dashboard_charter_path
        expect(response.body).to include('Solo Charter')
        expect(response.body).to include('Group Charter')
      end

      it 'displays goal fields' do
        get new_dashboard_charter_path
        expect(response.body).to include('Goal Title')
      end
    end

    context 'when user already has a solo charter' do
      let(:customer) { create(:user, :customer, name: 'Test User') }

      before do
        sign_in customer
        create(:group, :solo_charter, owner: customer)
      end

      it 'shows warning about existing solo charter' do
        get new_dashboard_charter_path
        expect(response.body).to include('You already have a solo charter')
      end
    end
  end

  describe 'POST /dashboard/charters' do
    let(:customer) { create(:user, :customer, name: 'Test User') }

    before { sign_in customer }

    context 'with valid solo charter params' do
      let(:valid_params) do
        {
          group: {
            charter_type: 'solo',
            group_goals_attributes: {
              '0' => { title: 'My first goal', description: 'Description' }
            }
          }
        }
      end

      it 'creates a new charter (group)' do
        expect do
          post dashboard_charters_path, params: valid_params
        end.to change(Group, :count).by(1)
      end

      it 'creates associated goals' do
        expect do
          post dashboard_charters_path, params: valid_params
        end.to change(Goal, :count).by(1)
      end

      it 'redirects to customer dashboard with success message' do
        post dashboard_charters_path, params: valid_params
        expect(response).to redirect_to(dashboard_customer_path)
        follow_redirect!
        expect(response.body).to include('Charter created successfully')
      end

      it 'auto-generates name for solo charter' do
        post dashboard_charters_path, params: valid_params
        charter = Group.last
        expect(charter.name).to eq("Test User's Charter")
      end

      it 'sets user_count to 1' do
        post dashboard_charters_path, params: valid_params
        charter = Group.last
        expect(charter.user_count).to eq(1)
      end
    end

    context 'with valid group charter params' do
      let(:valid_params) do
        {
          group: {
            charter_type: 'group',
            name: 'My Group Charter',
            group_goals_attributes: {
              '0' => { title: 'Group goal 1' },
              '1' => { title: 'Group goal 2' }
            }
          }
        }
      end

      it 'creates a group charter with the provided name' do
        post dashboard_charters_path, params: valid_params
        charter = Group.last
        expect(charter.name).to eq('My Group Charter')
      end

      it 'creates multiple goals' do
        expect do
          post dashboard_charters_path, params: valid_params
        end.to change(Goal, :count).by(2)
      end
    end

    context 'with invalid params (no goals)' do
      let(:invalid_params) do
        {
          group: {
            charter_type: 'solo',
            group_goals_attributes: {}
          }
        }
      end

      it 'creates a charter even without goals (validation not required)' do
        expect do
          post dashboard_charters_path, params: invalid_params
        end.to change(Group, :count).by(1)
      end
    end

    context 'with goal missing title' do
      let(:invalid_params) do
        {
          group: {
            charter_type: 'solo',
            group_goals_attributes: {
              '0' => { title: '', description: 'No title' }
            }
          }
        }
      end

      it 'does not create the charter due to goal validation' do
        expect do
          post dashboard_charters_path, params: invalid_params
        end.not_to change(Group, :count)
      end

      it 'renders the new form with errors' do
        post dashboard_charters_path, params: invalid_params
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include('Create Your Charter')
      end
    end

    context 'with too many goals' do
      let(:params_with_many_goals) do
        goals = (0..20).to_h do |i|
          [i.to_s, { title: "Goal #{i}" }]
        end
        {
          group: {
            charter_type: 'solo',
            group_goals_attributes: goals
          }
        }
      end

      it 'rejects charters with more than 20 goals' do
        expect do
          post dashboard_charters_path, params: params_with_many_goals
        end.not_to change(Group, :count)
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context 'when user already has a solo charter' do
      before do
        create(:group, :solo_charter, owner: customer)
      end

      it 'rejects a second solo charter' do
        params = {
          group: {
            charter_type: 'solo',
            group_goals_attributes: { '0' => { title: 'Goal' } }
          }
        }
        expect do
          post dashboard_charters_path, params: params
        end.not_to change(Group, :count)
        expect(response).to have_http_status(:unprocessable_content)
      end

      it 'still allows creating a group charter' do
        params = {
          group: {
            charter_type: 'group',
            name: 'Study Group',
            group_goals_attributes: { '0' => { title: 'Goal' } }
          }
        }
        expect do
          post dashboard_charters_path, params: params
        end.to change(Group, :count).by(1)
      end
    end
  end

  describe 'GET /dashboard/charters' do
    let(:customer) { create(:user, :customer, name: 'Test User') }

    before { sign_in customer }

    it 'returns a successful response' do
      get dashboard_charters_path
      expect(response).to have_http_status(:success)
    end

    it 'displays group charters heading' do
      get dashboard_charters_path
      expect(response.body).to include('Group Charters')
    end

    it 'shows group charters but not solo charters' do
      create(:group, :solo_charter, owner: customer)
      create(:group, owner: customer, name: 'Study Group')

      get dashboard_charters_path
      expect(response.body).to include('Study Group')
      expect(response.body).not_to include('Test User&#39;s Charter')
    end
  end

  describe 'GET /dashboard/charters/:id' do
    let(:customer) { create(:user, :customer) }
    let(:charter) { create(:group, :charter, owner: customer) }

    before { sign_in customer }

    it 'returns a successful response' do
      get dashboard_charter_path(charter)
      expect(response).to have_http_status(:success)
    end

    it 'displays the charter name' do
      get dashboard_charter_path(charter)
      expect(response.body).to include(charter.name)
    end

    it 'displays charter goals' do
      get dashboard_charter_path(charter)
      charter.group_goals.each do |goal|
        expect(response.body).to include(goal.title)
      end
    end

    it 'returns 404 for another user charter' do
      other_user = create(:user)
      other_charter = create(:group, owner: other_user)
      get dashboard_charter_path(other_charter)
      expect(response).to have_http_status(:not_found)
    end
  end

  describe 'GET /dashboard/charters/:id/edit' do
    let(:customer) { create(:user, :customer) }
    let(:charter) { create(:group, :charter, owner: customer) }

    before { sign_in customer }

    it 'returns a successful response' do
      get edit_dashboard_charter_path(charter)
      expect(response).to have_http_status(:success)
    end

    it 'renders the edit form' do
      get edit_dashboard_charter_path(charter)
      expect(response.body).to include('Edit Your Charter')
    end
  end

  describe 'PATCH /dashboard/charters/:id' do
    let(:customer) { create(:user, :customer) }
    let(:charter) { create(:group, :charter, owner: customer, goals_count: 2) }

    before { sign_in customer }

    it 'updates the charter name' do
      patch dashboard_charter_path(charter), params: {
        group: { name: 'Updated Name', group_goals_attributes: {} }
      }
      expect(charter.reload.name).to eq('Updated Name')
    end

    it 'redirects to show page on success' do
      patch dashboard_charter_path(charter), params: {
        group: { name: 'Updated Name', group_goals_attributes: {} }
      }
      expect(response).to redirect_to(dashboard_charter_path(charter))
    end

    it 'adds new goals' do
      expect do
        patch dashboard_charter_path(charter), params: {
          group: {
            group_goals_attributes: {
              '0' => { title: 'New Goal' }
            }
          }
        }
      end.to change { charter.group_goals.count }.by(1)
    end

    it 'removes goals via _destroy' do
      goal = charter.group_goals.first
      expect do
        patch dashboard_charter_path(charter), params: {
          group: {
            group_goals_attributes: {
              '0' => { id: goal.id, _destroy: '1' }
            }
          }
        }
      end.to change { charter.group_goals.count }.by(-1)
    end
  end
end
