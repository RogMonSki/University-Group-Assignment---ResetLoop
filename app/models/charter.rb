# frozen_string_literal: true

# == Schema Information
#
# Table name: charters
#
#  id           :bigint           not null, primary key
#  completed_at :datetime
#  name         :string           not null
#  reset        :boolean          default(FALSE), not null
#  solo         :boolean          default(FALSE), not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  group_id     :bigint
#  user_id      :bigint
#
# Indexes
#
#  index_charters_on_completed_at  (completed_at)
#  index_charters_on_group_id      (group_id)
#  index_charters_on_user_id       (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (group_id => groups.id)
#  fk_rails_...  (user_id => users.id)
#
class Charter < ApplicationRecord
  MAX_GOALS = 20

  belongs_to :user, optional: true
  belongs_to :group, class_name: 'Core::Group', optional: true

  has_many :goals, as: :owner, dependent: :destroy

  accepts_nested_attributes_for :goals,
                                allow_destroy: true,
                                reject_if: :all_blank

  attr_accessor :charter_type

  validates :name, presence: true
  validate :exactly_one_owner
  validate :goals_count_within_limit
  validate :solo_charter_uniqueness, on: :create
  validate :group_charter_uniqueness, on: :create

  scope :solo, -> { where(solo: true) }
  scope :group_charters, -> { where(solo: false) }
  scope :reset_charters, -> { where(reset: true) }
  scope :non_reset, -> { where(reset: false) }
  scope :completed, -> { where.not(completed_at: nil) }
  scope :incomplete, -> { where(completed_at: nil) }

  def completed?
    completed_at.present?
  end

  def all_goals_completed?
    goals.exists? && goals.all?(&:status)
  end

  def completed_goals_count
    goals.where(status: true).count
  end

  def total_goals_count
    goals.count
  end

  def progress_percentage
    total = total_goals_count
    total.positive? ? (completed_goals_count * 100.0 / total).round : 0
  end

  private

  def exactly_one_owner
    return if user_id.present? ^ group_id.present?

    errors.add(:base, 'A charter must belong to exactly one owner (user or group).')
  end

  def goals_count_within_limit
    return unless goals.size > MAX_GOALS

    errors.add(:goals, "cannot exceed #{MAX_GOALS} goals per charter")
  end

  def solo_charter_uniqueness
    return unless solo? && user_id.present?
    return if reset? # Multiple reset charters are allowed

    return unless Charter.exists?(user_id: user_id, solo: true, reset: false)

    errors.add(:base, 'You already have a solo charter. Only one solo charter is allowed.')
  end

  def group_charter_uniqueness
    return unless !solo? && group_id.present?
    return unless Charter.exists?(group_id: group_id)

    errors.add(:base, 'This group already has a charter.')
  end
end
