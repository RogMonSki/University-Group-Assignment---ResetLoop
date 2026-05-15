# frozen_string_literal: true

# == Schema Information
#
# Table name: groups
#
#  id                    :bigint           not null, primary key
#  invite_token          :string
#  leader_warnings_count :integer          default(0), not null
#  name                  :string           not null
#  user_count            :integer          default(1), not null
#  created_at            :datetime         not null
#  updated_at            :datetime         not null
#  owner_id              :bigint           not null
#
# Indexes
#
#  index_groups_on_invite_token  (invite_token) UNIQUE
#  index_groups_on_owner_id      (owner_id)
#
# Foreign Keys
#
#  fk_rails_...  (owner_id => users.id)
#
module Core
  # Represents a user group with membership limits, invite tokens, and ownership.
  class Group < ApplicationRecord
    self.table_name = 'groups'

    PLAN_MEMBER_LIMITS = { 'free' => 5, 'professional' => 20, 'enterprise' => 100 }.freeze
    WARNINGS_BEFORE_REMOVAL = 1

    belongs_to :owner, class_name: 'User'
    has_many :group_memberships, class_name: 'Core::GroupMembership', dependent: :destroy
    has_many :members, through: :group_memberships, source: :user
    has_one :charter, class_name: 'Charter', dependent: :destroy
    has_many :check_ins, through: :members

    before_create :generate_invite_token

    validates :name, presence: true,
                     format: { without: /[\r\n]/, message: 'must not contain line breaks' }

    def member_limit
      PLAN_MEMBER_LIMITS[owner.user_subscriptions&.plan_name || 'free']
    end

    def full?
      user_count >= member_limit
    end

    def member?(user)
      owner == user || group_memberships.exists?(user_id: user.id)
    end

    def regenerate_invite_token!
      update!(invite_token: SecureRandom.urlsafe_base64(12))
    end

    def warnings_count_for(user)
      return leader_warnings_count if owner_id == user.id

      group_memberships.find_by(user_id: user.id)&.warnings_count || 0
    end

    def transfer_ownership!
      oldest_membership = group_memberships.order(created_at: :asc).first
      return unless oldest_membership

      new_owner_id = oldest_membership.user_id
      oldest_membership.destroy
      update!(owner_id: new_owner_id)
    end

    private

    def generate_invite_token
      self.invite_token = SecureRandom.urlsafe_base64(12)
    end
  end
end
