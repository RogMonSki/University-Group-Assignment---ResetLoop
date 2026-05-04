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

    validates :user_id, uniqueness: { scope: :group_id }
    validate :not_group_owner
    validate :group_not_full

    after_create  { Core::Group.increment_counter(:user_count, group_id) } # rubocop:disable Rails/SkipsModelValidations
    after_destroy { Core::Group.decrement_counter(:user_count, group_id) } # rubocop:disable Rails/SkipsModelValidations

    private

    def not_group_owner
      return unless group&.owner_id == user_id

      errors.add(:base, 'The group owner is already counted as a member.')
    end

    def group_not_full
      return unless group&.full?

      errors.add(:base, "This group has reached its member limit (#{group.member_limit}).")
    end
  end
end
