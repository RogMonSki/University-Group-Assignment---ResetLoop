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
      let!(:charter) { create(:charter, :solo, user: user) }

      it 'renders the reset charter form' do
        get new_reset_dashboard_customer_charters_path
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Reset Your Charter')
      end

      it 'pre-populates goals from the active charter' do
        create(:goal, owner: charter, title: 'Existing Goal')
        get new_reset_dashboard_customer_charters_path
        expect(response.body).to include('Existing Goal')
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

    it 'does not allow setting reset via params' do
      post create_reset_dashboard_customer_charters_path, params: {
        charter: {
          reset: false,
          goals_attributes: {
            '0' => { title: 'New Reset Goal' }
          }
        }
      }
      new_charter = Charter.order(:created_at).last
      expect(new_charter.reset?).to be true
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
    end
  end

  describe 'Dashboard reset popup' do
    it 'shows the popup when reset_flag is true' do
      user.update!(reset_flag: true)
      get dashboard_customer_path
      expect(response.body).to include('Welcome Back!')
      expect(response.body).to include('reset-popup-modal')
    end

    it 'does not show the popup when reset_flag is false' do
      user.update!(reset_flag: false)
      get dashboard_customer_path
      expect(response.body).not_to include('Welcome Back!')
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
  end
end
