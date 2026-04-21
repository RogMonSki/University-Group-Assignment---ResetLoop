# frozen_string_literal: true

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
