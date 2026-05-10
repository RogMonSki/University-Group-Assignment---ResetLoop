# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Reset Charter Flow' do
  include Devise::Test::IntegrationHelpers

  let(:user) { create(:user, :customer) }

  before do
    sign_in(user)
  end

  describe 'PATCH /dashboard/customer/dismiss_reset' do
    it 'sets reset_flag to false and redirects to the dashboard' do
      user.update!(reset_flag: true)
      patch dismiss_reset_dashboard_customer_path
      expect(user.reload.reset_flag).to be false
      expect(response).to redirect_to(dashboard_customer_path)
    end

    it 'works even when reset_flag is already false' do
      user.update!(reset_flag: false)
      patch dismiss_reset_dashboard_customer_path
      expect(user.reload.reset_flag).to be false
      expect(response).to redirect_to(dashboard_customer_path)
    end
  end

  describe 'GET /dashboard/customer/charters/new_reset' do
    context 'when the user has an existing charter' do
      let(:charter) { create(:charter, :solo, user: user) }

      it 'renders the reset charter form' do
        charter
        get new_reset_dashboard_customer_charters_path
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Reset Your Charter')
      end
    end

    context 'when the user has no charter' do
      it 'redirects to the dashboard with an alert' do
        get new_reset_dashboard_customer_charters_path
        expect(response).to redirect_to(dashboard_customer_path)
        expect(flash[:alert]).to eq('No existing charter to reset.')
      end
    end
  end

  describe 'POST /dashboard/customer/charters/create_reset' do
    let!(:original_charter) { create(:charter, :solo, user: user) }

    it 'creates a reset charter' do
      expect do
        post create_reset_dashboard_customer_charters_path, params: {
          charter: {
            goals_attributes: {
              '0' => { title: 'New Reset Goal', description: 'Get back on track' }
            }
          }
        }
      end.to change(Charter, :count).by(1)

      new_charter = Charter.order(:created_at).last
      expect(new_charter.reset?).to be true
      expect(new_charter.user).to eq(user)
    end

    it 'clears the reset_flag on success' do
      user.update!(reset_flag: true)
      post create_reset_dashboard_customer_charters_path, params: {
        charter: {
          goals_attributes: {
            '0' => { title: 'New Reset Goal' }
          }
        }
      }
      expect(user.reload.reset_flag).to be false
    end

    it 'does not delete the original charter' do
      expect do
        post create_reset_dashboard_customer_charters_path, params: {
          charter: {
            goals_attributes: {
              '0' => { title: 'New Reset Goal' }
            }
          }
        }
      end.not_to(change { Charter.exists?(original_charter.id) })
    end

    it 'redirects to the dashboard on success' do
      post create_reset_dashboard_customer_charters_path, params: {
        charter: {
          goals_attributes: {
            '0' => { title: 'New Reset Goal' }
          }
        }
      }
      expect(response).to redirect_to(dashboard_customer_path)
      expect(flash[:notice]).to eq('Reset charter created successfully!')
    end

    it 'rejects requests with reset param' do
      expect do
        post create_reset_dashboard_customer_charters_path, params: {
          charter: {
            reset: false,
            goals_attributes: {
              '0' => { title: 'New Reset Goal' }
            }
          }
        }
      end.to raise_error(ActionController::UnpermittedParameters)
    end

    it 'renders new_reset on validation failure' do
      goals_attrs = {}
      21.times do |i|
        goals_attrs[i.to_s] = { title: "Goal #{i}" }
      end

      post create_reset_dashboard_customer_charters_path, params: {
        charter: { goals_attributes: goals_attrs }
      }
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include('Reset Your Charter')
    end

    it 'allows creating multiple reset charters' do
      create(:charter, :solo, :reset, user: user)

      expect do
        post create_reset_dashboard_customer_charters_path, params: {
          charter: {
            goals_attributes: {
              '0' => { title: 'Another Reset Goal' }
            }
          }
        }
      end.to change(Charter, :count).by(1)

      expect(user.reset_charters.count).to eq(2)
    end

    it 'creates charter with zero goals when all goals are blank' do
      expect do
        post create_reset_dashboard_customer_charters_path, params: {
          charter: { goals_attributes: { '0' => { title: '', description: '' } } }
        }
      end.to change(Charter, :count).by(1)

      expect(Charter.last.goals.count).to eq(0)
    end
  end

  describe 'Dashboard reset popup' do
    it 'shows the popup when reset_flag is true' do
      user.update!(reset_flag: true)
      get dashboard_customer_path
      expect(response.body).to include('data-testid="reset-popup-modal"')
    end

    it 'does not show the popup when reset_flag is false' do
      user.update!(reset_flag: false)
      get dashboard_customer_path
      expect(response.body).not_to include('data-testid="reset-popup-modal"')
    end

    it 'displays the active charter on the dashboard' do
      charter = create(:charter, :solo, user: user)
      get dashboard_customer_path
      expect(response.body).to include(CGI.escapeHTML(charter.name))
    end

    it 'displays the reset charter when one exists' do
      create(:charter, :solo, user: user)
      reset_charter = create(:charter, :solo, :reset, user: user,
                                                      name: "#{user.name}'s Charter")
      get dashboard_customer_path
      expect(response.body).to include(CGI.escapeHTML(reset_charter.name))
    end

    it 'displays the original charter after reset charter is completed' do
      original = create(:charter, :solo, user: user)
      reset = create(:charter, :solo, :reset, user: user, completed_at: Time.current,
                                              name: "#{user.name}'s Reset Charter")
      get dashboard_customer_path
      expect(response.body).to include(CGI.escapeHTML(original.name))
      expect(response.body).not_to include(CGI.escapeHTML(reset.name))
    end

    it 'shows the View Resets button when user has completed resets' do
      create(:charter, :solo, user: user)
      create(:charter, :solo, :reset, user: user, completed_at: Time.current)
      get dashboard_customer_path
      expect(response.body).to include('data-testid="view-resets-link"')
    end

    it 'does not show the View Resets button when user has no completed resets' do
      create(:charter, :solo, user: user)
      get dashboard_customer_path
      expect(response.body).not_to include('data-testid="view-resets-link"')
    end
  end

  describe 'Reset charter completion via goal toggle' do
    let!(:original_charter) { create(:charter, :solo, user: user) }
    let!(:reset_charter) { create(:charter, :solo, :reset, user: user) }
    let!(:goal) { create(:goal, owner: reset_charter) }

    it 'marks the reset charter as completed when the last goal is toggled' do
      patch dashboard_customer_charter_goal_path(reset_charter, goal)
      expect(reset_charter.reload.completed_at).to be_present
    end

    it 'redirects to the dashboard with a celebration popup' do
      patch dashboard_customer_charter_goal_path(reset_charter, goal)
      expect(response).to redirect_to(dashboard_customer_path)
      follow_redirect!
      expect(response.body).to include('data-testid="reset-celebration-modal"')
    end

    it 'stores the completed charter ID in flash' do
      patch dashboard_customer_charter_goal_path(reset_charter, goal)
      expect(flash[:reset_completed_charter_id]).to eq(reset_charter.id)
    end

    it 'makes the original charter active after reset completion' do
      patch dashboard_customer_charter_goal_path(reset_charter, goal)
      expect(user.reload.active_charter).to eq(original_charter)
    end

    it 'does not mark a standard charter as completed when all goals are done' do
      other_user = create(:user, :customer)
      standard_charter = create(:charter, :solo, user: other_user)
      standard_goal = create(:goal, owner: standard_charter)
      sign_in other_user
      patch dashboard_customer_charter_goal_path(standard_charter, standard_goal)
      expect(standard_charter.reload.completed_at).to be_nil
    end

    it 'prevents toggling goals on a completed reset charter' do
      reset_charter.update!(completed_at: Time.current)
      goal.update!(status: true)
      patch dashboard_customer_charter_goal_path(reset_charter, goal)
      expect(response).to redirect_to(dashboard_customer_path)
      follow_redirect!
      expect(response.body).to include('This reset charter is completed and cannot be modified')
    end

    it 'prevents toggling an incomplete goal on a completed reset charter' do
      reset_charter.update!(completed_at: Time.current)
      goal.update!(status: false)
      patch dashboard_customer_charter_goal_path(reset_charter, goal)
      expect(response).to redirect_to(dashboard_customer_path)
      follow_redirect!
      expect(response.body).to include('This reset charter is completed and cannot be modified')
      expect(goal.reload.status).to be false
    end

    it 'redirects to dashboard when completing last reset goal' do
      patch dashboard_customer_charter_goal_path(reset_charter, goal),
            headers: { 'Accept' => 'text/vnd.turbo-stream.html' }
      expect(response).to redirect_to(dashboard_customer_path)
    end
  end

  describe 'POST /dashboard/customer/charters/skip_reset' do
    let!(:original_charter) { create(:charter, :solo, user: user) }

    before do
      create(:charter, :solo, :reset, user: user)
    end

    it 'destroys incomplete reset charters and sets reset_flag to false' do
      user.update!(reset_flag: true)
      expect { post skip_reset_dashboard_customer_charters_path }.to change(Charter, :count).by(-1)
      expect(user.reload.reset_flag).to be false
    end

    it 'does not destroy the original solo charter' do
      post skip_reset_dashboard_customer_charters_path
      expect(Charter.exists?(original_charter.id)).to be true
    end

    it 'does not destroy completed reset charters' do
      completed_reset = create(:charter, :solo, :reset, user: user, completed_at: Time.current)
      post skip_reset_dashboard_customer_charters_path
      expect(Charter.exists?(completed_reset.id)).to be true
    end

    it 'redirects to the dashboard with a notice' do
      post skip_reset_dashboard_customer_charters_path
      expect(response).to redirect_to(dashboard_customer_path)
      follow_redirect!
      expect(response.body).to include('Welcome back')
    end

    it 'makes the original charter active after skip' do
      post skip_reset_dashboard_customer_charters_path
      expect(user.reload.active_charter).to eq(original_charter)
    end

    it 'is a no-op when no incomplete reset charters exist' do
      Charter.reset_charters.incomplete.destroy_all
      expect { post skip_reset_dashboard_customer_charters_path }.not_to change(Charter, :count)
      expect(user.reload.reset_flag).to be false
    end
  end
end
