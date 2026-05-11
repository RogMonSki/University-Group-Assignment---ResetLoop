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
require 'rails_helper'

RSpec.describe Goal do
  it 'is valid with a title and an owner' do
    user = create(:user)
    goal = described_class.new(title: 'Run 5k', owner: user)
    expect(goal).to be_valid
  end

  it 'is invalid without a title' do
    goal = described_class.new(title: nil, owner: create(:charter))
    expect(goal).not_to be_valid
    expect(goal.errors[:title]).to be_present
  end

  it 'is invalid with a blank title' do
    goal = described_class.new(title: '', owner: create(:charter))
    expect(goal).not_to be_valid
    expect(goal.errors[:title]).to be_present
  end

  describe 'associations' do
    it 'has many check_ins through check_in_goals' do
      goal = create(:goal, :for_charter)
      check_in = create(:check_in, :text)
      check_in.goals << goal
      expect(goal.check_ins).to include(check_in)
    end
  end

  describe '.incomplete scope' do
    it 'returns only goals with status false' do
      charter = create(:charter)
      incomplete = create(:goal, owner: charter, status: false)
      complete = create(:goal, :completed, owner: charter)
      expect(described_class.incomplete).to include(incomplete)
      expect(described_class.incomplete).not_to include(complete)
    end
  end

  describe 'completed_at tracking' do
    let(:goal) { create(:goal, :for_charter, status: false) }

    it 'sets completed_at when status changes to true' do
      goal.update!(status: true)
      expect(goal.completed_at).not_to be_nil
      expect(goal.completed_at).to be_within(1.second).of(Time.current)
    end

    it 'clears completed_at when status changes back to false' do
      goal.update!(status: true)
      goal.update!(status: false)
      expect(goal.completed_at).to be_nil
    end

    it 'does not change completed_at when status does not change' do
      goal.update!(status: true)
      completed_time = goal.completed_at
      goal.update!(title: 'Updated Title')
      expect(goal.reload.completed_at.to_i).to eq(completed_time.to_i)
    end
  end

  describe '.completed_this_week scope' do
    it 'returns goals completed this week' do
      charter = create(:charter)
      recent = create(:goal, owner: charter, status: true, completed_at: 1.day.ago)
      old = create(:goal, owner: charter, status: true, completed_at: 2.weeks.ago)

      expect(described_class.completed_this_week).to include(recent)
      expect(described_class.completed_this_week).not_to include(old)
    end

    it 'excludes incomplete goals' do
      charter = create(:charter)
      create(:goal, owner: charter, status: false, completed_at: nil)

      expect(described_class.completed_this_week).to be_empty
    end
  end
end
