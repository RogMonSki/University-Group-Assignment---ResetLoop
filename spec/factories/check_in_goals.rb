# frozen_string_literal: true

# == Schema Information
#
# Table name: check_in_goals
#
#  id          :bigint           not null, primary key
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  check_in_id :bigint           not null
#  goal_id     :bigint           not null
#
# Indexes
#
#  index_check_in_goals_on_check_in_id              (check_in_id)
#  index_check_in_goals_on_check_in_id_and_goal_id  (check_in_id,goal_id) UNIQUE
#  index_check_in_goals_on_goal_id                  (goal_id)
#
# Foreign Keys
#
#  fk_rails_...  (check_in_id => check_ins.id)
#  fk_rails_...  (goal_id => goals.id)
#
FactoryBot.define do
  factory :check_in_goal do
    association :check_in, factory: %i[check_in text]
    association :goal, :for_charter
  end
end
