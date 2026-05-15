# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Dashboard::Groups' do
  include Devise::Test::IntegrationHelpers

  let(:customer) { create(:user, :customer) }

  describe 'GET /dashboard/groups/new' do
    context 'when not logged in' do
      it 'redirects to login' do
        get new_dashboard_customer_group_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in' do
      before { sign_in customer }

      it 'returns success' do
        get new_dashboard_customer_group_path
        expect(response).to have_http_status(:success)
      end
    end
  end

  describe 'POST /dashboard/groups' do
    before { sign_in customer }

    it 'creates a group with valid params' do
      expect do
        post dashboard_customer_groups_path, params: { group: { name: 'Study Squad' } }
      end.to change(Core::Group, :count).by(1)
    end

    it 'sets the current user as owner' do
      post dashboard_customer_groups_path, params: { group: { name: 'My Group' } }
      expect(Core::Group.last.owner).to eq(customer)
    end

    it 'redirects to group dashboard on success' do
      post dashboard_customer_groups_path, params: { group: { name: 'My Group' } }
      expect(response).to redirect_to(dashboard_customer_group_path(Core::Group.last))
    end

    it 'renders new with errors for invalid params' do
      post dashboard_customer_groups_path, params: { group: { name: '' } }
      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe 'GET /dashboard/groups/:id' do
    let(:group) { create(:group, owner: customer) }

    before { sign_in customer }

    it 'returns success for group member' do
      get dashboard_customer_group_path(group)
      expect(response).to have_http_status(:success)
    end

    it 'redirects non-members' do
      outsider = create(:user, :customer)
      sign_in outsider
      get dashboard_customer_group_path(group)
      expect(response).to redirect_to(dashboard_customer_path)
    end

    it 'shows check-ins from group members' do
      member = create(:user, :customer)
      create(:group_membership, group: group, user: member)
      charter = create(:charter, group: group, solo: false)
      goal = create(:goal, owner: charter)
      check_in = create(:check_in, user: member, check_in_type: :text, title: 'Member check-in')
      create(:check_in_goal, check_in: check_in, goal: goal)
      get dashboard_customer_group_path(group)
      expect(response.body).to include('Member check-in')
      expect(response.body).to include('Group Check-Ins')
    end

    it 'shows check-ins from the group owner' do
      charter = create(:charter, group: group, solo: false)
      goal = create(:goal, owner: charter)
      check_in = create(:check_in, user: customer, check_in_type: :text, title: 'Owner check-in')
      create(:check_in_goal, check_in: check_in, goal: goal)
      get dashboard_customer_group_path(group)
      expect(response.body).to include('Owner check-in')
    end

    it 'does not show check-ins from non-members' do
      outsider = create(:user, :customer)
      create(:check_in, user: outsider, check_in_type: :text, title: 'Outsider check-in')
      get dashboard_customer_group_path(group)
      expect(response.body).not_to include('Outsider check-in')
    end

    it 'does not show flagged check-ins on group page' do
      member = create(:user, :customer)
      create(:group_membership, group: group, user: member)
      create(:check_in, user: member, check_in_type: :text, title: 'Flagged', flagged_for_deletion: true)
      get dashboard_customer_group_path(group)
      expect(response.body).not_to include('Flagged')
    end

    it 'does not show the Group Check-Ins section when there are none' do
      get dashboard_customer_group_path(group)
      expect(response.body).not_to include('Group Check-Ins')
    end
  end

  describe 'PATCH /dashboard/groups/:id/regenerate_invite' do
    let!(:group) { create(:group, owner: customer) }

    context 'when not logged in' do
      it 'redirects to login page' do
        patch regenerate_invite_dashboard_customer_group_path(group)
        expect(response).to redirect_to(new_user_session_path)
      end

      it 'does not regenerate the token' do
        old_token = group.invite_token
        patch regenerate_invite_dashboard_customer_group_path(group)
        expect(group.reload.invite_token).to eq(old_token)
      end
    end

    context 'when logged in as group owner' do
      before { sign_in customer }

      it 'regenerates the invite token' do
        old_token = group.invite_token
        patch regenerate_invite_dashboard_customer_group_path(group)
        expect(group.reload.invite_token).not_to eq(old_token)
      end

      it 'redirects to invite page with a notice' do
        patch regenerate_invite_dashboard_customer_group_path(group)
        expect(response).to redirect_to(invite_dashboard_customer_group_path(group))
        expect(flash[:notice]).to be_present
      end
    end

    context 'when logged in as regular member (non-owner)' do
      let(:member) { create(:user, :customer) }

      before do
        create(:group_membership, group: group, user: member)
        sign_in member
      end

      it 'denies access and redirects to group page' do
        patch regenerate_invite_dashboard_customer_group_path(group)
        expect(response).to redirect_to(dashboard_customer_group_path(group))
        expect(flash[:alert]).to be_present
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before { sign_in admin }

      it 'regenerates the invite token' do
        old_token = group.invite_token
        patch regenerate_invite_dashboard_customer_group_path(group)
        expect(group.reload.invite_token).not_to eq(old_token)
      end

      it 'redirects to invite page with a notice' do
        patch regenerate_invite_dashboard_customer_group_path(group)
        expect(response).to redirect_to(invite_dashboard_customer_group_path(group))
        expect(flash[:notice]).to be_present
      end
    end
  end

  describe 'DELETE /dashboard/groups/:id/remove_member' do
    let!(:group) { create(:group, owner: customer) }
    let(:member) { create(:user, :customer) }

    context 'when not logged in' do
      before { create(:group_membership, group: group, user: member) }

      it 'redirects to login page' do
        delete remove_member_dashboard_customer_group_path(group, user_id: member.id)
        expect(response).to redirect_to(new_user_session_path)
      end

      it 'does not remove the member' do
        expect do
          delete remove_member_dashboard_customer_group_path(group, user_id: member.id)
        end.not_to change(Core::GroupMembership, :count)
      end
    end

    context 'when logged in as group owner' do
      before do
        create(:group_membership, group: group, user: member)
        sign_in customer
      end

      it 'removes the member successfully' do
        expect do
          delete remove_member_dashboard_customer_group_path(group, user_id: member.id)
        end.to change(Core::GroupMembership, :count).by(-1)
      end

      it 'redirects to group page with a notice' do
        delete remove_member_dashboard_customer_group_path(group, user_id: member.id)
        expect(response).to redirect_to(dashboard_customer_group_path(group))
        expect(flash[:notice]).to be_present
      end

      it 'cannot remove the group owner' do
        delete remove_member_dashboard_customer_group_path(group, user_id: customer.id)
        expect(response).to redirect_to(dashboard_customer_group_path(group))
        expect(flash[:alert]).to include('Cannot remove the group owner')
      end

      it 'redirects with alert for non-member' do
        outsider = create(:user, :customer)
        delete remove_member_dashboard_customer_group_path(group, user_id: outsider.id)
        expect(response).to redirect_to(dashboard_customer_group_path(group))
        expect(flash[:alert]).to include('Member not found')
      end
    end

    context 'when logged in as regular member (non-owner)' do
      let(:other_member) { create(:user, :customer) }

      before do
        create(:group_membership, group: group, user: member)
        create(:group_membership, group: group, user: other_member)
        sign_in other_member
      end

      it 'denies access and redirects to group page' do
        delete remove_member_dashboard_customer_group_path(group, user_id: member.id)
        expect(response).to redirect_to(dashboard_customer_group_path(group))
        expect(flash[:alert]).to include('Only the group leader')
      end

      it 'does not remove the member' do
        expect do
          delete remove_member_dashboard_customer_group_path(group, user_id: member.id)
        end.not_to change(Core::GroupMembership, :count)
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before do
        create(:group_membership, group: group, user: member)
        sign_in admin
      end

      it 'removes the member successfully' do
        expect do
          delete remove_member_dashboard_customer_group_path(group, user_id: member.id)
        end.to change(Core::GroupMembership, :count).by(-1)
      end

      it 'redirects to group page with a notice' do
        delete remove_member_dashboard_customer_group_path(group, user_id: member.id)
        expect(response).to redirect_to(dashboard_customer_group_path(group))
        expect(flash[:notice]).to be_present
      end
    end
  end

  describe 'DELETE /dashboard/groups/:id' do
    let!(:group) { create(:group, owner: customer) }

    context 'when not logged in' do
      it 'redirects to login page' do
        delete dashboard_customer_group_path(group)
        expect(response).to redirect_to(new_user_session_path)
      end

      it 'does not delete the group' do
        expect do
          delete dashboard_customer_group_path(group)
        end.not_to change(Core::Group, :count)
      end
    end

    context 'when logged in as customer' do
      before { sign_in customer }

      it 'denies access and redirects to root' do
        delete dashboard_customer_group_path(group)
        expect(response).to redirect_to(root_path)
      end

      it 'does not delete the group' do
        expect do
          delete dashboard_customer_group_path(group)
        end.not_to change(Core::Group, :count)
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }

      before { sign_in manager }

      it 'denies access and redirects to customer dashboard' do
        delete dashboard_customer_group_path(group)
        expect(response).to redirect_to(dashboard_customer_path)
      end

      it 'does not delete the group' do
        expect do
          delete dashboard_customer_group_path(group)
        end.not_to change(Core::Group, :count)
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before { sign_in admin }

      it 'deletes the group' do
        expect do
          delete dashboard_customer_group_path(group)
        end.to change(Core::Group, :count).by(-1)
      end

      it 'redirects to admin dashboard' do
        delete dashboard_customer_group_path(group)
        expect(response).to redirect_to(dashboard_admin_path)
      end

      it 'sets a flash notice on success' do
        delete dashboard_customer_group_path(group)
        expect(flash[:notice]).to be_present
      end

      it 'cascade-deletes associated memberships' do
        create(:group_membership, group: group, user: create(:user))
        expect do
          delete dashboard_customer_group_path(group)
        end.to change(Core::GroupMembership, :count).by(-1)
      end

      it 'cascade-deletes associated charter' do
        create(:charter, group: group, solo: false)
        expect do
          delete dashboard_customer_group_path(group)
        end.to change(Charter, :count).by(-1)
      end
    end
  end

  describe 'POST /dashboard/groups/:id/warn_member' do
    before { ActiveJob::Base.queue_adapter = :test }

    let!(:group) { create(:group, owner: customer) }
    let(:member) { create(:user, :customer) }

    context 'when not logged in' do
      before { create(:group_membership, group: group, user: member) }

      it 'redirects to login page' do
        post warn_member_dashboard_customer_group_path(group), params: { user_id: member.id }
        expect(response).to redirect_to(new_user_session_path)
      end

      it 'does not change warnings count' do
        expect do
          post warn_member_dashboard_customer_group_path(group), params: { user_id: member.id }
        end.not_to(change { group.group_memberships.find_by(user: member)&.warnings_count })
      end

      it 'does not send a warning email' do
        expect do
          post warn_member_dashboard_customer_group_path(group), params: { user_id: member.id }
        end.not_to have_enqueued_mail(WarningMailer)
      end
    end

    context 'when logged in as customer' do
      before do
        create(:group_membership, group: group, user: member)
        sign_in customer
      end

      it 'denies access and redirects to root' do
        post warn_member_dashboard_customer_group_path(group), params: { user_id: member.id }
        expect(response).to redirect_to(root_path)
      end

      it 'does not change warnings count' do
        expect do
          post warn_member_dashboard_customer_group_path(group), params: { user_id: member.id }
        end.not_to(change { group.group_memberships.find_by(user: member)&.warnings_count })
      end

      it 'does not send a warning email' do
        expect do
          post warn_member_dashboard_customer_group_path(group), params: { user_id: member.id }
        end.not_to have_enqueued_mail(WarningMailer)
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }

      before do
        create(:group_membership, group: group, user: member)
        sign_in manager
      end

      it 'denies access and redirects to customer dashboard' do
        post warn_member_dashboard_customer_group_path(group), params: { user_id: member.id }
        expect(response).to redirect_to(dashboard_customer_path)
      end

      it 'does not change warnings count' do
        expect do
          post warn_member_dashboard_customer_group_path(group), params: { user_id: member.id }
        end.not_to(change { group.group_memberships.find_by(user: member)&.warnings_count })
      end

      it 'does not send a warning email' do
        expect do
          post warn_member_dashboard_customer_group_path(group), params: { user_id: member.id }
        end.not_to have_enqueued_mail(WarningMailer)
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before { sign_in admin }

      context 'when warning a regular member' do
        before { create(:group_membership, group: group, user: member) }

        it 'removes the member when warnings reach threshold' do
          expect do
            post warn_member_dashboard_customer_group_path(group), params: { user_id: member.id }
          end.to change(Core::GroupMembership, :count).by(-1)
        end

        it 'redirects to admin dashboard' do
          post warn_member_dashboard_customer_group_path(group), params: { user_id: member.id }
          expect(response).to redirect_to(dashboard_admin_path)
        end

        it 'sets a flash notice' do
          post warn_member_dashboard_customer_group_path(group), params: { user_id: member.id }
          expect(flash[:notice]).to be_present
        end

        it 'sends a removal notice email to the member' do
          expect do
            post warn_member_dashboard_customer_group_path(group), params: { user_id: member.id }
          end.to have_enqueued_mail(WarningMailer, :removal_notice).with(member, group.name)
        end

        context 'when warnings have not yet reached threshold' do
          before do
            stub_const('Core::Group::WARNINGS_BEFORE_REMOVAL', 3)
            group.group_memberships.find_by(user: member).update!(warnings_count: 0)
          end

          it 'sends a warning notice email to the member' do
            expect do
              post warn_member_dashboard_customer_group_path(group), params: { user_id: member.id }
            end.to have_enqueued_mail(WarningMailer, :warning_notice).with(member, group.name)
          end

          it 'does not remove the member' do
            expect do
              post warn_member_dashboard_customer_group_path(group), params: { user_id: member.id }
            end.not_to change(Core::GroupMembership, :count)
          end
        end
      end

      context 'when warning the group leader' do
        before { create(:group_membership, group: group, user: create(:user, :customer)) }

        it 'increments leader_warnings_count' do
          expect do
            post warn_member_dashboard_customer_group_path(group), params: { user_id: customer.id }
          end.to change { group.reload.leader_warnings_count }.by(1)
        end

        it 'redirects to admin dashboard' do
          post warn_member_dashboard_customer_group_path(group), params: { user_id: customer.id }
          expect(response).to redirect_to(dashboard_admin_path)
        end

        context 'when leader reaches threshold with other members present' do
          let(:new_owner) { create(:user, :customer) }

          before do
            create(:group_membership, group: group, user: new_owner, created_at: 1.day.ago)
          end

          it 'transfers ownership to another member' do
            post warn_member_dashboard_customer_group_path(group), params: { user_id: customer.id }
            expect(group.reload.owner).to eq(new_owner)
          end

          it 'sets a flash notice about transfer' do
            post warn_member_dashboard_customer_group_path(group), params: { user_id: customer.id }
            expect(flash[:notice]).to include('Ownership transferred')
          end

          it 'sends a removal notice email to the leader' do
            expect do
              post warn_member_dashboard_customer_group_path(group), params: { user_id: customer.id }
            end.to have_enqueued_mail(WarningMailer, :removal_notice).with(customer, group.name)
          end
        end

        context 'when leader reaches threshold with no other members' do
          let!(:solo_group) { create(:group, owner: customer) }

          it 'destroys the group' do
            expect do
              post warn_member_dashboard_customer_group_path(solo_group), params: { user_id: customer.id }
            end.to change(Core::Group, :count).by(-1)
          end

          it 'sets a flash notice about deletion' do
            post warn_member_dashboard_customer_group_path(solo_group), params: { user_id: customer.id }
            expect(flash[:notice]).to include('deleted')
          end

          it 'sends a removal notice email to the leader' do
            expect do
              post warn_member_dashboard_customer_group_path(solo_group), params: { user_id: customer.id }
            end.to have_enqueued_mail(WarningMailer, :removal_notice).with(customer, solo_group.name)
          end
        end

        context 'when leader warning has not yet reached threshold' do
          before do
            stub_const('Core::Group::WARNINGS_BEFORE_REMOVAL', 3)
            group.update!(leader_warnings_count: 0)
          end

          it 'sends a warning notice email to the leader' do
            expect do
              post warn_member_dashboard_customer_group_path(group), params: { user_id: customer.id }
            end.to have_enqueued_mail(WarningMailer, :warning_notice).with(customer, group.name)
          end

          it 'does not remove the leader' do
            expect do
              post warn_member_dashboard_customer_group_path(group), params: { user_id: customer.id }
            end.not_to(change { group.reload.owner_id })
          end
        end
      end

      context 'when warning a non-member' do
        it 'returns an alert flash' do
          outsider = create(:user, :customer)
          post warn_member_dashboard_customer_group_path(group), params: { user_id: outsider.id }
          expect(flash[:alert]).to include('Member not found')
        end

        it 'does not enqueue any warning email' do
          outsider = create(:user, :customer)
          expect do
            post warn_member_dashboard_customer_group_path(group), params: { user_id: outsider.id }
          end.not_to have_enqueued_mail(WarningMailer)
        end
      end
    end
  end

  describe 'GET /dashboard/groups/join/:token' do
    let(:group) { create(:group, owner: customer) }
    let(:joiner) { create(:user, :customer) }

    context 'when logged in' do
      before { sign_in joiner }

      it 'joins the group and redirects to group dashboard' do
        get join_dashboard_customer_groups_path(token: group.invite_token)
        expect(response).to redirect_to(dashboard_customer_group_path(group))
        expect(group.members.reload).to include(joiner)
      end

      it 'shows an alert for invalid token' do
        get join_dashboard_customer_groups_path(token: 'bad-token')
        expect(response).to redirect_to(dashboard_customer_path)
        expect(flash[:alert]).to include('Invalid or expired')
      end

      it 'handles already-a-member gracefully' do
        create(:group_membership, group: group, user: joiner)
        get join_dashboard_customer_groups_path(token: group.invite_token)
        expect(response).to redirect_to(dashboard_customer_group_path(group))
        expect(flash[:notice]).to include('already a member')
      end
    end

    context 'when not logged in' do
      it 'redirects to login' do
        get join_dashboard_customer_groups_path(token: group.invite_token)
        expect(response).to redirect_to(new_user_session_path)
      end
    end
  end
end
