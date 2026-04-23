# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Dashboard::Groups' do
  include Devise::Test::IntegrationHelpers

  let(:customer) { create(:user, :customer) }

  describe 'GET /dashboard/groups/new' do
    context 'when not logged in' do
      it 'redirects to login' do
        get new_dashboard_group_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in' do
      before { sign_in customer }

      it 'returns success' do
        get new_dashboard_group_path
        expect(response).to have_http_status(:success)
      end
    end
  end

  describe 'POST /dashboard/groups' do
    before { sign_in customer }

    it 'creates a group with valid params' do
      expect do
        post dashboard_groups_path, params: { group: { name: 'Study Squad' } }
      end.to change(Group, :count).by(1)
    end

    it 'sets the current user as owner' do
      post dashboard_groups_path, params: { group: { name: 'My Group' } }
      expect(Group.last.owner).to eq(customer)
    end

    it 'redirects to group dashboard on success' do
      post dashboard_groups_path, params: { group: { name: 'My Group' } }
      expect(response).to redirect_to(dashboard_group_path(Group.last))
    end

    it 'renders new with errors for invalid params' do
      post dashboard_groups_path, params: { group: { name: '' } }
      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe 'GET /dashboard/groups/:id' do
    let(:group) { create(:group, owner: customer) }

    before { sign_in customer }

    it 'returns success for group member' do
      get dashboard_group_path(group)
      expect(response).to have_http_status(:success)
    end

    it 'redirects non-members' do
      outsider = create(:user, :customer)
      sign_in outsider
      get dashboard_group_path(group)
      expect(response).to redirect_to(dashboard_customer_path)
    end
  end

  describe 'GET /dashboard/groups/join/:token' do
    let(:group) { create(:group, owner: customer) }
    let(:joiner) { create(:user, :customer) }

    context 'when logged in' do
      before { sign_in joiner }

      it 'joins the group and redirects to group dashboard' do
        get join_dashboard_groups_path(token: group.invite_token)
        expect(response).to redirect_to(dashboard_group_path(group))
        expect(group.members.reload).to include(joiner)
      end

      it 'shows an alert for invalid token' do
        get join_dashboard_groups_path(token: 'bad-token')
        expect(response).to redirect_to(dashboard_customer_path)
        expect(flash[:alert]).to include('Invalid or expired')
      end

      it 'handles already-a-member gracefully' do
        create(:group_membership, group: group, user: joiner)
        get join_dashboard_groups_path(token: group.invite_token)
        expect(response).to redirect_to(dashboard_group_path(group))
        expect(flash[:notice]).to include('already a member')
      end
    end

    context 'when not logged in' do
      it 'redirects to login' do
        get join_dashboard_groups_path(token: group.invite_token)
        expect(response).to redirect_to(new_user_session_path)
      end
    end
  end
end
