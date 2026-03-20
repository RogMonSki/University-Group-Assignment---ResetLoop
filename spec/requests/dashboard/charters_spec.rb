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
  end

  describe 'POST /dashboard/charter' do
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
          post dashboard_charter_path, params: valid_params
        end.to change(Group, :count).by(1)
      end

      it 'creates associated goals' do
        expect do
          post dashboard_charter_path, params: valid_params
        end.to change(Goal, :count).by(1)
      end

      it 'redirects to customer dashboard with success message' do
        post dashboard_charter_path, params: valid_params
        expect(response).to redirect_to(dashboard_customer_path)
        follow_redirect!
        expect(response.body).to include('Charter created successfully')
      end

      it 'auto-generates name for solo charter' do
        post dashboard_charter_path, params: valid_params
        charter = Group.last
        expect(charter.name).to eq("Test User's Charter")
      end

      it 'sets user_count to 1' do
        post dashboard_charter_path, params: valid_params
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
        post dashboard_charter_path, params: valid_params
        charter = Group.last
        expect(charter.name).to eq('My Group Charter')
      end

      it 'creates multiple goals' do
        expect do
          post dashboard_charter_path, params: valid_params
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
          post dashboard_charter_path, params: invalid_params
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
          post dashboard_charter_path, params: invalid_params
        end.not_to change(Group, :count)
      end

      it 'renders the new form with errors' do
        post dashboard_charter_path, params: invalid_params
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include('Create Your Charter')
      end
    end

    context 'with too many goals' do
      let(:params_with_many_goals) do
        goals = (0..20).each_with_object({}) do |i, hash|
          hash[i.to_s] = { title: "Goal #{i}" }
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
          post dashboard_charter_path, params: params_with_many_goals
        end.not_to change(Group, :count)
        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end
end
