# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Dashboard::Charters' do
  include Devise::Test::IntegrationHelpers

  describe 'GET /dashboard/charters/new' do
    context 'when not logged in' do
      it 'redirects to login page' do
        get new_dashboard_customer_charter_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'returns a successful response' do
        get new_dashboard_customer_charter_path
        expect(response).to have_http_status(:success)
      end

      it 'renders the new charter form' do
        get new_dashboard_customer_charter_path
        expect(response.body).to include('Create Your Charter')
      end

      it 'does not display charter type selection' do
        get new_dashboard_customer_charter_path
        expect(response.body).not_to include('Solo Charter')
        expect(response.body).not_to include('Group Charter')
      end

      it 'displays goal fields' do
        get new_dashboard_customer_charter_path
        expect(response.body).to include('Goal Title')
      end
    end
  end

  describe 'POST /dashboard/charters' do
    let(:customer) { create(:user, :customer, name: 'Test User') }

    before { sign_in customer }

    context 'with valid params' do
      let(:valid_params) do
        {
          charter: {
            goals_attributes: {
              '0' => { title: 'My first goal', description: 'Description' }
            }
          }
        }
      end

      it 'creates a new solo charter' do
        expect do
          post dashboard_customer_charters_path, params: valid_params
        end.to change(Charter, :count).by(1)
      end

      it 'creates associated goals' do
        expect do
          post dashboard_customer_charters_path, params: valid_params
        end.to change(Goal, :count).by(1)
      end

      it 'redirects to customer dashboard with success message' do
        post dashboard_customer_charters_path, params: valid_params
        expect(response).to redirect_to(dashboard_customer_path)
        follow_redirect!
        expect(response.body).to include('Charter created successfully')
      end

      it 'auto-generates name for solo charter' do
        post dashboard_customer_charters_path, params: valid_params
        charter = Charter.last
        expect(charter.name).to eq("Test User's Charter")
      end

      it 'marks the charter as solo' do
        post dashboard_customer_charters_path, params: valid_params
        expect(Charter.last.solo).to be true
      end

      it 'rejects requests with reset param' do
        expect do
          post dashboard_customer_charters_path, params: {
            charter: {
              reset: true,
              goals_attributes: {
                '0' => { title: 'My first goal', description: 'Description' }
              }
            }
          }
        end.to raise_error(ActionController::UnpermittedParameters)
      end
    end

    context 'when user already has a solo charter' do
      before { create(:charter, :solo, user: customer) }

      it 'rejects a second solo charter' do
        params = {
          charter: {
            goals_attributes: { '0' => { title: 'Goal' } }
          }
        }
        expect do
          post dashboard_customer_charters_path, params: params
        end.not_to change(Charter, :count)
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context 'with a goal missing title' do
      let(:invalid_params) do
        {
          charter: {
            goals_attributes: {
              '0' => { title: '', description: 'No title' }
            }
          }
        }
      end

      it 'does not create the charter due to goal validation' do
        expect do
          post dashboard_customer_charters_path, params: invalid_params
        end.not_to change(Charter, :count)
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context 'with too many goals' do
      let(:params_with_many_goals) do
        goals = (0..20).to_h { |i| [i.to_s, { title: "Goal #{i}" }] }
        { charter: { goals_attributes: goals } }
      end

      it 'rejects charters with more than 20 goals' do
        expect do
          post dashboard_customer_charters_path, params: params_with_many_goals
        end.not_to change(Charter, :count)
        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end

  describe 'GET /dashboard/charters/:id' do
    let(:customer) { create(:user, :customer) }
    let(:charter) { create(:charter, :solo, :with_goals, user: customer) }

    before { sign_in customer }

    it 'returns a successful response' do
      get dashboard_customer_charter_path(charter)
      expect(response).to have_http_status(:success)
    end

    it 'displays the charter name' do
      get dashboard_customer_charter_path(charter)
      expect(response.body).to include(ERB::Util.html_escape(charter.name))
    end

    it 'displays charter goals' do
      get dashboard_customer_charter_path(charter)
      charter.goals.each do |goal|
        expect(response.body).to include(goal.title)
      end
    end

    it 'redirects unauthorized user' do
      other_user = create(:user)
      other_charter = create(:charter, :solo, user: other_user)
      get dashboard_customer_charter_path(other_charter)
      expect(response).to redirect_to(dashboard_customer_path)
      expect(flash[:alert]).to eq('You are not authorized to access this charter.')
    end
  end

  describe 'GET /dashboard/charters/:id/edit' do
    let(:customer) { create(:user, :customer) }
    let(:charter) { create(:charter, :solo, :with_goals, user: customer) }

    before { sign_in customer }

    it 'returns a successful response' do
      get edit_dashboard_customer_charter_path(charter)
      expect(response).to have_http_status(:success)
    end

    it 'renders the edit form' do
      get edit_dashboard_customer_charter_path(charter)
      expect(response.body).to include('Edit Your Charter')
    end
  end

  describe 'PATCH /dashboard/charters/:id' do
    let(:customer) { create(:user, :customer) }
    let(:charter) { create(:charter, :solo, :with_goals, user: customer, goals_count: 2) }

    context 'when logged in as the owner' do
      before { sign_in customer }

      it 'adds new goals' do
        expect do
          patch dashboard_customer_charter_path(charter), params: {
            charter: {
              goals_attributes: { '0' => { title: 'New Goal' } }
            }
          }
        end.to change { charter.goals.count }.by(1)
      end

      it 'removes goals via _destroy' do
        goal = charter.goals.first
        expect do
          patch dashboard_customer_charter_path(charter), params: {
            charter: {
              goals_attributes: { '0' => { id: goal.id, _destroy: '1' } }
            }
          }
        end.to change { charter.goals.count }.by(-1)
      end

      it 'redirects to show page on success' do
        patch dashboard_customer_charter_path(charter), params: {
          charter: { name: charter.name }
        }
        expect(response).to redirect_to(dashboard_customer_charter_path(charter))
      end
    end

    context 'when logged in as an admin' do
      let(:admin) { create(:user, role: :admin) }

      before { sign_in admin }

      it 'updates the charter and redirects to admin dashboard' do
        patch dashboard_customer_charter_path(charter), params: {
          charter: { name: 'Admin Updated Name' }
        }
        expect(charter.reload.name).to eq('Admin Updated Name')
        expect(response).to redirect_to(dashboard_admin_path)
      end
    end
  end

  describe 'DELETE /dashboard/charters/:id' do
    let(:customer) { create(:user, :customer) }
    let!(:charter) { create(:charter, :solo, user: customer) }

    context 'when not logged in' do
      it 'redirects to login page' do
        delete dashboard_customer_charter_path(charter)
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before { sign_in admin }

      it 'deletes the charter' do
        expect do
          delete dashboard_customer_charter_path(charter)
        end.to change(Charter, :count).by(-1)

        expect(Charter.exists?(charter.id)).to be false
      end

      it 'sends a deletion email to the charter owner' do
        ActiveJob::Base.queue_adapter = :test
        expect do
          delete dashboard_customer_charter_path(charter)
        end.to have_enqueued_email(CharterMailer, :deletion_notice).with(customer, charter.name)
      end

      it 'redirects to the admin dashboard' do
        delete dashboard_customer_charter_path(charter)
        expect(response).to redirect_to(dashboard_admin_path)
      end
    end

    context 'when logged in as the charter owner' do
      before { sign_in customer }

      it 'does not delete the charter' do
        expect do
          delete dashboard_customer_charter_path(charter)
        end.not_to(change(Charter, :count))
      end

      it 'redirects to root with an access denied notice' do
        delete dashboard_customer_charter_path(charter)
        expect(response).to redirect_to(root_path)
      end
    end

    context 'when logged in as a different customer' do
      let(:other_customer) { create(:user, :customer) }

      before { sign_in other_customer }

      it 'does not delete the charter' do
        expect do
          delete dashboard_customer_charter_path(charter)
        end.not_to(change(Charter, :count))
      end

      it 'redirects to root with an access denied notice' do
        delete dashboard_customer_charter_path(charter)
        expect(response).to redirect_to(root_path)
      end
    end
  end
end
