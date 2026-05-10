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
module Core
  # Tracks which goals a group member has prioritised for their personal view.
  class MemberFocusedGoal < ApplicationRecord
    belongs_to :group_membership, class_name: 'Core::GroupMembership'
    belongs_to :goal

    validates :goal_id, uniqueness: { scope: :group_membership_id }
  end
end
