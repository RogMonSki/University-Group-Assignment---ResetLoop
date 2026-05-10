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
module Core
  # Links users to groups as members, enforcing uniqueness and group capacity.
  class GroupMembership < ApplicationRecord
    self.table_name = 'group_memberships'

    belongs_to :group, class_name: 'Core::Group'
    belongs_to :user
    has_many :member_focused_goals, class_name: 'Core::MemberFocusedGoal', dependent: :destroy
    has_many :focused_goals,
             -> { order('core_member_focused_goals.priority ASC') },
             through: :member_focused_goals,
             source: :goal

    validates :user_id, uniqueness: { scope: :group_id }
    validate :group_not_full, unless: :owner_membership?

    after_create  :increment_group_counter, unless: :owner_membership?
    after_destroy :decrement_group_counter, unless: :owner_membership?

    def goal_focused?(goal_id)
      member_focused_goals.exists?(goal_id: goal_id)
    end

    def toggle_goal_focus!(goal_id) # rubocop:disable Naming/PredicateMethod
      focused = member_focused_goals.find_by(goal_id: goal_id)
      if focused
        focused.destroy!
        false
      else
        priority = (member_focused_goals.maximum(:priority) || 0) + 1
        member_focused_goals.create!(goal_id: goal_id, priority: priority)
        true
      end
    end

    private

    def owner_membership?
      group&.owner_id == user_id
    end

    def group_not_full
      return unless group&.full?

      errors.add(:base, "This group has reached its member limit (#{group.member_limit}).")
    end

    def increment_group_counter
      Core::Group.increment_counter(:user_count, group_id) # rubocop:disable Rails/SkipsModelValidations
    end

    def decrement_group_counter
      Core::Group.decrement_counter(:user_count, group_id) # rubocop:disable Rails/SkipsModelValidations
    end
  end
end
