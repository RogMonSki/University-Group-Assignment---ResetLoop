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
require 'rails_helper'

RSpec.describe CheckInGoal do
  describe 'associations' do
    it 'belongs to a check_in' do
      check_in_goal = build(:check_in_goal)
      expect(check_in_goal.check_in).to be_a(CheckIn)
    end

    it 'belongs to a goal' do
      check_in_goal = build(:check_in_goal)
      expect(check_in_goal.goal).to be_a(Goal)
    end
  end

  describe 'uniqueness' do
    it 'does not allow duplicate check_in and goal pairs' do
      check_in_goal = create(:check_in_goal)
      duplicate = build(:check_in_goal, check_in: check_in_goal.check_in, goal: check_in_goal.goal)
      expect { duplicate.save! }.to raise_error(ActiveRecord::RecordNotUnique)
    end
  end
end
