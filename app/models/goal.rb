# frozen_string_literal: true

# == Schema Information
#
# Table name: goals
#
#  id          :bigint           not null, primary key
#  description :text
#  owner_type  :string           not null
#  status      :boolean          default(FALSE)
#  title       :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  owner_id    :bigint           not null
#
# Indexes
#
#  index_goals_on_owner  (owner_type,owner_id)
#
class Goal < ApplicationRecord
  belongs_to :owner, polymorphic: true

  has_many :check_in_goals, dependent: :destroy
  has_many :check_ins, through: :check_in_goals

  scope :incomplete, -> { where(status: false) }

  validates :title, presence: true
end
