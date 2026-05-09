# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Dashboard::Charters::Goals' do
  include Devise::Test::IntegrationHelpers

  let(:customer) { create(:user, :customer) }
  let(:charter) { create(:charter, :solo, :with_goals, user: customer, goals_count: 2) }

  describe 'PATCH /dashboard/charters/:charter_id/goals/:id' do
    context 'when not logged in' do
      it 'redirects to login page' do
        goal = charter.goals.first
        patch dashboard_customer_charter_goal_path(charter, goal)
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in' do
      before { sign_in customer }

      it 'toggles goal status from false to true' do
        goal = charter.goals.first
        expect(goal.status).to be false

        patch dashboard_customer_charter_goal_path(charter, goal)
        expect(goal.reload.status).to be true
      end

      it 'toggles goal status from true to false' do
        goal = charter.goals.first
        goal.update!(status: true)

        patch dashboard_customer_charter_goal_path(charter, goal)
        expect(goal.reload.status).to be false
      end

      it 'updates progress bar when unchecking a goal via turbo stream' do
        charter.goals.each { |g| g.update!(status: true) }
        goal = charter.goals.first

        patch dashboard_customer_charter_goal_path(charter, goal), headers: { 'Accept' => 'text/vnd.turbo-stream.html' }
        expect(response.body).to include('1/2 goals completed')
        expect(response.body).to include('width: 50%')
      end

      it 'responds with turbo stream for turbo stream requests' do
        goal = charter.goals.first
        patch dashboard_customer_charter_goal_path(charter, goal), headers: { 'Accept' => 'text/vnd.turbo-stream.html' }
        expect(response.media_type).to eq('text/vnd.turbo-stream.html')
        expect(response.body).to include("goal_#{goal.id}")
        expect(response.body).to include("progress_charter_#{charter.id}")
      end

      it 'updates progress bar in turbo stream response' do
        goal = charter.goals.first
        patch dashboard_customer_charter_goal_path(charter, goal), headers: { 'Accept' => 'text/vnd.turbo-stream.html' }
        expect(response.body).to include('1/2 goals completed')
        expect(response.body).to include('width: 50%')
      end

      it 'redirects to charter show page for HTML requests' do
        goal = charter.goals.first
        patch dashboard_customer_charter_goal_path(charter, goal)
        expect(response).to redirect_to(dashboard_customer_charter_path(charter))
      end

      it 'returns unauthorized for another user charter' do
        other_user = create(:user)
        other_charter = create(:charter, :solo, :with_goals, user: other_user, goals_count: 1)
        goal = other_charter.goals.first

        patch dashboard_customer_charter_goal_path(other_charter, goal)
        expect(response).to redirect_to(dashboard_customer_path)
        expect(flash[:alert]).to eq('You are not authorized to modify this goal.')
      end

      it 'updates progress bar for group charter goals via turbo stream' do
        group = create(:group)
        group.members << customer
        group_charter = create(:charter, :with_goals, group: group, goals_count: 4)
        goal = group_charter.goals.first

        patch dashboard_customer_charter_goal_path(group_charter, goal),
              headers: { 'Accept' => 'text/vnd.turbo-stream.html' }
        expect(response.media_type).to eq('text/vnd.turbo-stream.html')
        expect(response.body).to include('1/4 goals completed')
        expect(response.body).to include('width: 25%')
      end
    end
  end
end
