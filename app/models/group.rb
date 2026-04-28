# frozen_string_literal: true

# == Schema Information
#
# Table name: groups
#
#  id           :bigint           not null, primary key
#  invite_token :string
#  name         :string           not null
#  user_count   :integer          default(1), not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  owner_id     :bigint           not null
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
class Group < ApplicationRecord
  PLAN_MEMBER_LIMITS = { 'free' => 5, 'professional' => 20, 'enterprise' => 100 }.freeze

  belongs_to :owner, class_name: 'User'
  has_many :group_memberships, dependent: :destroy
  has_many :members, through: :group_memberships, source: :user
  has_one :charter, dependent: :destroy

  before_create :generate_invite_token

  validates :name, presence: true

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

  private

  def generate_invite_token
    self.invite_token = SecureRandom.urlsafe_base64(12)
  end
end
