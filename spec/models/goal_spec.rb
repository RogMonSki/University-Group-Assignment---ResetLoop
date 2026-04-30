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
require 'rails_helper'

RSpec.describe Goal do
  it 'is valid with a title and an owner' do
    user = create(:user)
    goal = described_class.new(title: 'Run 5k', owner: user)
    expect(goal).to be_valid
  end

  it 'is invalid without a title' do
    goal = described_class.new(title: nil)
    expect(goal).not_to be_valid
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
end
