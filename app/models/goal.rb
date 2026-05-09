# frozen_string_literal: true

# == Schema Information
#
# Table name: goals
#
#  id           :bigint           not null, primary key
#  completed_at :datetime
#  description  :text
#  owner_type   :string           not null
#  status       :boolean          default(FALSE)
#  title        :string
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  owner_id     :bigint           not null
#
# Indexes
#
#  index_goals_on_owner  (owner_type,owner_id)
#
class Goal < ApplicationRecord
  belongs_to :owner, polymorphic: true

  has_many :check_in_goals, dependent: :destroy
  has_many :check_ins, through: :check_in_goals

  before_save :track_completion_time, if: :status_changed?

  scope :incomplete, -> { where(status: false) }
  scope :completed_this_week, -> { where(completed_at: Time.current.beginning_of_week..) }

  validates :title, presence: true

  private

  def track_completion_time
    if status?
      self.completed_at = Time.current if completed_at.nil?
    else
      self.completed_at = nil
    end
  end
end
