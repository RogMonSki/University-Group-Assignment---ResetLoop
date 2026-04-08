# frozen_string_literal: true

# == Schema Information
#
# Table name: groups
#
#  id         :bigint           not null, primary key
#  name       :string
#  user_count :integer
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  owner_id   :bigint
#
# Indexes
#
#  index_groups_on_owner_id  (owner_id)
#
# Foreign Keys
#
#  fk_rails_...  (owner_id => users.id)
#
class Group < ApplicationRecord
  MAX_GOALS = 20

  belongs_to :owner, class_name: 'User'

  has_many :group_goals, as: :owner, class_name: 'Goal', dependent: :destroy

  accepts_nested_attributes_for :group_goals,
                                allow_destroy: true,
                                reject_if: :all_blank

  validates :name, presence: true
  validate :goals_count_within_limit
  validate :solo_charter_uniqueness, on: :create

  # Virtual attribute for form logic (solo vs group charter type)
  attr_accessor :charter_type

  scope :charters,      ->(user) { where(owner: user) }
  scope :solo_charters, -> { where('name LIKE ?', "%'s Charter") }
  scope :this_week,     -> { where(created_at: Time.current.beginning_of_week..) }
  scope :this_month,    -> { where(created_at: Time.current.beginning_of_month..) }

  def solo_charter?
    name&.end_with?("'s Charter")
  end

  def display_name
    name
  end

  private

  def goals_count_within_limit
    return unless group_goals.size > MAX_GOALS

    errors.add(:group_goals, "cannot exceed #{MAX_GOALS} goals per charter")
  end

  def solo_charter_uniqueness
    return unless solo_charter?
    return if owner_id.blank?

    existing = Group.where(owner_id: owner_id)
    existing = existing.where.not(id: id) if persisted?
    return unless existing.any?(&:solo_charter?)

    errors.add(:base, 'You already have a solo charter. Only one solo charter is allowed.')
  end
end
