# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Group do
  describe 'associations' do
    let(:user) { create(:user) }
    let(:group) { create(:group, owner: user) }

    it 'belongs to owner (User)' do
      expect(group.owner).to eq(user)
    end

    it 'has many group_goals' do
      goal1 = create(:goal, owner: group, title: 'Goal 1')
      goal2 = create(:goal, owner: group, title: 'Goal 2')
      expect(group.group_goals).to include(goal1, goal2)
    end

    it 'destroys associated goals when group is destroyed' do
      create(:goal, owner: group, title: 'Goal')
      expect { group.destroy }.to change(Goal, :count).by(-1)
    end
  end

  describe 'validations' do
    let(:user) { create(:user) }

    it 'requires name to be present' do
      group = build(:group, owner: user, name: nil)
      expect(group).not_to be_valid
      expect(group.errors[:name]).to include("can't be blank")
    end

    describe 'goals_count_within_limit' do
      let(:group) { create(:group, owner: user) }

      it 'allows up to 20 goals' do
        Group::MAX_GOALS.times { group.group_goals.build(title: 'Goal') }
        expect(group).to be_valid
      end

      it 'rejects more than 20 goals' do
        (Group::MAX_GOALS + 1).times { group.group_goals.build(title: 'Goal') }
        expect(group).not_to be_valid
        expect(group.errors[:group_goals]).to include("cannot exceed #{Group::MAX_GOALS} goals per charter")
      end
    end

    describe 'solo_charter_uniqueness' do
      let(:user) { create(:user, name: 'Test User') }

      it 'allows creating the first solo charter' do
        charter = build(:group, :solo_charter, owner: user)
        expect(charter).to be_valid
      end

      it 'prevents creating a second solo charter for the same user' do
        create(:group, :solo_charter, owner: user)
        second = build(:group, :solo_charter, owner: user)
        expect(second).not_to be_valid
        expect(second.errors[:base]).to include('You already have a solo charter. Only one solo charter is allowed.')
      end

      it 'allows creating group charters when a solo charter exists' do
        create(:group, :solo_charter, owner: user)
        group_charter = build(:group, owner: user, name: 'My Group')
        expect(group_charter).to be_valid
      end

      it 'allows different users to each have a solo charter' do
        other_user = create(:user, name: 'Other User')
        create(:group, :solo_charter, owner: user)
        other_solo = build(:group, :solo_charter, owner: other_user)
        expect(other_solo).to be_valid
      end
    end
  end

  describe 'nested attributes' do
    let(:user) { create(:user) }

    it 'accepts nested attributes for goals' do
      group = described_class.create!(
        owner: user,
        name: 'Test Charter',
        user_count: 1,
        group_goals_attributes: [
          { title: 'First goal', description: 'Description 1' },
          { title: 'Second goal', description: 'Description 2' }
        ]
      )
      expect(group.group_goals.count).to eq(2)
    end

    it 'rejects blank goal attributes' do
      group = described_class.create!(
        owner: user,
        name: 'Test Charter',
        user_count: 1,
        group_goals_attributes: [
          { title: 'Valid goal' },
          { title: '', description: '' }
        ]
      )
      expect(group.group_goals.count).to eq(1)
    end

    it 'allows destroying goals via nested attributes' do
      group = create(:group, :charter, owner: user, goals_count: 2)
      goal_to_destroy = group.group_goals.first

      group.update!(
        group_goals_attributes: [
          { id: goal_to_destroy.id, _destroy: '1' }
        ]
      )

      expect(group.group_goals.count).to eq(1)
    end
  end

  describe '#solo_charter?' do
    let(:user) { create(:user, name: 'John Doe') }

    it "returns true when name ends with 's Charter" do
      group = create(:group, owner: user, name: "John Doe's Charter")
      expect(group.solo_charter?).to be true
    end

    it 'returns false for regular group names' do
      group = create(:group, owner: user, name: 'Study Group')
      expect(group.solo_charter?).to be false
    end
  end

  describe '.charters scope' do
    let(:user) { create(:user) }
    let(:other_user) { create(:user) }

    before do
      create(:group, owner: user, name: "#{user.name}'s Charter")
      create(:group, owner: user, name: 'User Group')
      create(:group, owner: other_user, name: 'Other Group')
    end

    it 'returns only groups owned by the specified user' do
      expect(described_class.charters(user).count).to eq(2)
    end

    it 'does not include groups owned by other users' do
      expect(described_class.charters(user).pluck(:name)).not_to include('Other Group')
    end
  end
end
