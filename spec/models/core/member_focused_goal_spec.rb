# frozen_string_literal: true

# == Schema Information
#
# Table name: core_member_focused_goals
#
#  id                  :bigint           not null, primary key
#  priority            :integer          default(0), not null
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  goal_id             :bigint           not null
#  group_membership_id :bigint           not null
#
# Indexes
#
#  idx_member_focused_goals_on_membership_and_goal         (group_membership_id,goal_id) UNIQUE
#  index_core_member_focused_goals_on_goal_id              (goal_id)
#  index_core_member_focused_goals_on_group_membership_id  (group_membership_id)
#
# Foreign Keys
#
#  fk_rails_...  (goal_id => goals.id)
#  fk_rails_...  (group_membership_id => group_memberships.id)
#
require 'rails_helper'

RSpec.describe Core::MemberFocusedGoal do
  let(:group) { create(:group) }
  let(:member) { create(:user) }
  let(:charter) { create(:charter, group: group, solo: false) }
  let(:goal) { create(:goal, owner: charter) }
  let(:membership) { create(:group_membership, group: group, user: member) }

  describe 'associations' do
    it 'belongs to a membership and a goal' do
      focused = described_class.create!(group_membership: membership, goal: goal)

      expect(focused.group_membership).to eq(membership)
      expect(focused.goal).to eq(goal)
    end
  end

  describe 'validations' do
    it 'enforces uniqueness of goal per membership' do
      described_class.create!(group_membership: membership, goal: goal)

      duplicate = described_class.new(group_membership: membership, goal: goal)
      expect(duplicate).not_to be_valid
    end
  end

  describe 'defaults' do
    it 'defaults priority to 0' do
      focused = described_class.new
      expect(focused.priority).to eq(0)
    end
  end
end
