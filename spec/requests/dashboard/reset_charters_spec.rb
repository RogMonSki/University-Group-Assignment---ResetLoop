# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Reset Charters' do
  include Devise::Test::IntegrationHelpers

  let(:user) { create(:user, :customer) }

  describe 'GET /dashboard/customer/reset_charters' do
    context 'when not logged in' do
      it 'redirects to login page' do
        get dashboard_customer_reset_charters_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in' do
      before { sign_in user }

      it 'returns a successful response' do
        get dashboard_customer_reset_charters_path
        expect(response).to have_http_status(:success)
      end

      it 'shows completed reset charters' do
        create(:charter, :solo, user: user)
        completed = create(:charter, :solo, :reset, user: user, completed_at: Time.current,
                                                    name: 'Completed Reset Charter')
        get dashboard_customer_reset_charters_path
        expect(response.body).to include(completed.name)
      end

      it 'does not show incomplete reset charters' do
        create(:charter, :solo, user: user)
        incomplete = create(:charter, :solo, :reset, user: user)
        get dashboard_customer_reset_charters_path
        expect(response.body).not_to include(incomplete.name)
      end

      it 'does not show other users reset charters' do
        other_user = create(:user, :customer)
        create(:charter, :solo, user: user)
        other_reset = create(:charter, :solo, :reset, user: other_user, completed_at: Time.current)
        get dashboard_customer_reset_charters_path
        expect(response.body).not_to include(other_reset.name)
      end

      it 'shows completed_at timestamp' do
        create(:charter, :solo, user: user)
        create(:charter, :solo, :reset, user: user, completed_at: Time.current)
        get dashboard_customer_reset_charters_path
        expect(response.body).to include('Completed')
      end
    end
  end

  describe 'GET /dashboard/customer/reset_charters/:id' do
    let!(:reset_charter) do
      create(:charter, :solo, :reset, user: user, completed_at: Time.current,
                                      name: 'My Completed Reset Charter')
    end
    # rubocop:disable RSpec/LetSetup
    let!(:goal) { create(:goal, owner: reset_charter, status: true, title: 'Reset Goal') }
    # rubocop:enable RSpec/LetSetup

    context 'when not logged in' do
      it 'redirects to login page' do
        get dashboard_customer_reset_charter_path(reset_charter)
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in' do
      before { sign_in user }

      it 'returns a successful response' do
        get dashboard_customer_reset_charter_path(reset_charter)
        expect(response).to have_http_status(:success)
      end

      it 'displays the charter name' do
        get dashboard_customer_reset_charter_path(reset_charter)
        expect(response.body).to include(reset_charter.name)
      end

      it 'displays the goals' do
        get dashboard_customer_reset_charter_path(reset_charter)
        expect(response.body).to include('Reset Goal')
      end

      it 'displays completion count' do
        get dashboard_customer_reset_charter_path(reset_charter)
        expect(response.body).to include('1/1 completed')
      end

      it 'returns 404 if the charter does not belong to the user' do
        other_user = create(:user, :customer)
        other_reset = create(:charter, :solo, :reset, user: other_user, completed_at: Time.current)
        get dashboard_customer_reset_charter_path(other_reset)
        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe 'GET /dashboard/customer/reset_charters/:id/check_ins' do
    let!(:reset_charter) { create(:charter, :solo, :reset, user: user, completed_at: Time.current) }
    let!(:goal) { create(:goal, owner: reset_charter) }

    context 'when not logged in' do
      it 'redirects to login page' do
        get check_ins_dashboard_customer_reset_charter_path(reset_charter)
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in' do
      before { sign_in user }

      it 'returns a successful response' do
        get check_ins_dashboard_customer_reset_charter_path(reset_charter)
        expect(response).to have_http_status(:success)
      end

      it 'displays check-ins tagged with reset charter goals' do
        check_in = create(:check_in, :text, user: user, title: 'Reset Check-in')
        create(:check_in_goal, check_in: check_in, goal: goal)
        get check_ins_dashboard_customer_reset_charter_path(reset_charter)
        expect(response.body).to include('Reset Check-in')
      end

      it 'does not display check-ins not tagged with reset charter goals' do
        other_charter = create(:charter, :solo, user: user)
        other_goal = create(:goal, owner: other_charter)
        check_in = create(:check_in, :text, user: user, title: 'Other Check-in')
        create(:check_in_goal, check_in: check_in, goal: other_goal)
        get check_ins_dashboard_customer_reset_charter_path(reset_charter)
        expect(response.body).not_to include('Other Check-in')
      end

      it 'displays check-ins older than subscription retention (365-day window)' do
        user.user_subscriptions.update!(plan_name: :free)
        old_check_in = create(:check_in, :text, user: user, created_at: 30.days.ago, title: 'Old Reset Check-in')
        create(:check_in_goal, check_in: old_check_in, goal: goal)
        get check_ins_dashboard_customer_reset_charter_path(reset_charter)
        expect(response.body).to include('Old Reset Check-in')
      end

      it 'does not display check-ins flagged for deletion' do
        flagged = create(:check_in, :text, user: user, flagged_for_deletion: true, title: 'Flagged Check-in')
        create(:check_in_goal, check_in: flagged, goal: goal)
        get check_ins_dashboard_customer_reset_charter_path(reset_charter)
        expect(response.body).not_to include('Flagged Check-in')
      end

      it 'returns 404 if the charter does not belong to the user' do
        other_user = create(:user, :customer)
        other_reset = create(:charter, :solo, :reset, user: other_user, completed_at: Time.current)
        get check_ins_dashboard_customer_reset_charter_path(other_reset)
        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
