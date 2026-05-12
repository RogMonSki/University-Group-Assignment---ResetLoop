# frozen_string_literal: true

# == Schema Information
#
# Table name: group_memberships
#
#  id             :bigint           not null, primary key
#  warnings_count :integer          default(0), not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  group_id       :bigint           not null
#  user_id        :bigint           not null
#
# Indexes
#
#  index_group_memberships_on_group_id              (group_id)
#  index_group_memberships_on_group_id_and_user_id  (group_id,user_id) UNIQUE
#  index_group_memberships_on_user_id               (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (group_id => groups.id)
#  fk_rails_...  (user_id => users.id)
#
require 'rails_helper'

RSpec.describe Core::GroupMembership do
  let(:leader) { create(:user) }
  let(:group) { create(:group, owner: leader) }

  describe 'Core::GroupMembership' do
    it 'increments user_count when a member joins' do
      expect do
        member = create(:user)
        create(:group_membership, group: group, user: member)
      end.to change { group.reload.user_count }.by(1)
    end

    it 'decrements user_count when a member leaves' do
      member = create(:user)
      membership = create(:group_membership, group: group, user: member)
      expect { membership.destroy }.to change { group.reload.user_count }.by(-1)
    end

    it 'allows the group owner to have a membership' do
      membership = build(:group_membership, group: group, user: leader)
      expect(membership).to be_valid
    end

    it 'does not increment user_count when owner gets a membership' do
      expect do
        create(:group_membership, group: group, user: leader)
      end.not_to(change { group.reload.user_count })
    end

    it 'does not decrement user_count when owner membership is destroyed' do
      membership = create(:group_membership, group: group, user: leader)
      expect { membership.destroy }.not_to(change { group.reload.user_count })
    end

    it 'allows owner membership even when group is full' do
      group.update!(user_count: group.member_limit)
      membership = build(:group_membership, group: group, user: leader)
      expect(membership).to be_valid
    end

    it 'prevents duplicate memberships' do
      member = create(:user)
      create(:group_membership, group: group, user: member)
      duplicate = build(:group_membership, group: group, user: member)
      expect { duplicate.save! }.to raise_error(ActiveRecord::RecordInvalid)
    end

    it 'prevents joining a full group' do
      group.update!(user_count: group.member_limit)
      outsider = create(:user)
      membership = build(:group_membership, group: group, user: outsider)
      expect(membership).not_to be_valid
      expect(membership.errors[:base]).to be_present
    end
  end

  describe 'goal focus' do
    let!(:charter) { create(:charter, group: group, solo: false) }
    let!(:goal) { create(:goal, owner: charter) }
    let(:membership) { create(:group_membership, group: group, user: create(:user)) }

    describe '#toggle_goal_focus!' do
      it 'focuses a goal and returns true' do
        result = membership.toggle_goal_focus!(goal.id)
        expect(result).to be true
        expect(membership.goal_focused?(goal.id)).to be true
      end

      it 'unfocuses a focused goal and returns false' do
        membership.toggle_goal_focus!(goal.id)
        result = membership.toggle_goal_focus!(goal.id)
        expect(result).to be false
        expect(membership.goal_focused?(goal.id)).to be false
      end

      it 'assigns incremental priority to focused goals' do
        goal2 = create(:goal, owner: charter)
        membership.toggle_goal_focus!(goal.id)
        membership.toggle_goal_focus!(goal2.id)

        priorities = membership.member_focused_goals.order(:priority).pluck(:priority)
        expect(priorities).to eq([1, 2])
      end
    end

    describe '#goal_focused?' do
      it 'returns false for an unfocused goal' do
        expect(membership.goal_focused?(goal.id)).to be false
      end

      it 'returns true for a focused goal' do
        membership.toggle_goal_focus!(goal.id)
        expect(membership.goal_focused?(goal.id)).to be true
      end
    end

    describe '#focused_goals' do
      it 'returns goals ordered by priority' do
        goal2 = create(:goal, owner: charter)
        goal3 = create(:goal, owner: charter)
        membership.toggle_goal_focus!(goal3.id)
        membership.toggle_goal_focus!(goal.id)
        membership.toggle_goal_focus!(goal2.id)

        expect(membership.focused_goals.pluck(:id)).to eq([goal3.id, goal.id, goal2.id])
      end
    end
  end
end
