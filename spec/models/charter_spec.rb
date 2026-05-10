# frozen_string_literal: true

# == Schema Information
#
# Table name: charters
#
#  id         :bigint           not null, primary key
#  name       :string           not null
#  reset      :boolean          default(FALSE), not null
#  solo       :boolean          default(FALSE), not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  group_id   :bigint
#  user_id    :bigint
#
# Indexes
#
#  index_charters_on_group_id  (group_id)
#  index_charters_on_user_id   (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (group_id => groups.id)
#  fk_rails_...  (user_id => users.id)
#
require 'rails_helper'

RSpec.describe Charter do
  let(:user) { create(:user, name: 'Test User') }
  let(:group) { create(:group) }

  describe 'solo charter' do
    subject(:charter) { build(:charter, :solo, user: user) }

    it 'is valid' do
      expect(charter).to be_valid
    end

    it 'is invalid without a name' do
      charter.name = nil
      expect(charter).not_to be_valid
      expect(charter.errors[:name]).to include("can't be blank")
    end

    it 'enforces solo charter uniqueness per user' do
      create(:charter, :solo, user: user)
      duplicate = build(:charter, :solo, user: user)
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:base]).to include('You already have a solo charter. Only one solo charter is allowed.')
    end

    it 'allows different users to each have a solo charter' do
      other_user = create(:user, name: 'Other User')
      create(:charter, :solo, user: user)
      other_solo = build(:charter, :solo, user: other_user)
      expect(other_solo).to be_valid
    end
  end

  describe 'group charter' do
    subject(:charter) { build(:charter, group: group) }

    it 'is valid' do
      expect(charter).to be_valid
    end

    it 'enforces one charter per group' do
      create(:charter, group: group)
      duplicate = build(:charter, group: group)
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:base]).to include('This group already has a charter.')
    end
  end

  describe 'owner validation' do
    it 'rejects a charter with no owner' do
      charter = build(:charter, :solo, user: nil, group: nil)
      charter.solo = false
      expect(charter).not_to be_valid
      expect(charter.errors[:base]).to include('A charter must belong to exactly one owner (user or group).')
    end

    it 'rejects a charter with both user and group set' do
      charter = build(:charter, user: user, group: group, solo: false)
      expect(charter).not_to be_valid
    end
  end

  describe 'goal limit' do
    let(:charter) { create(:charter, group: group) }

    it 'allows up to 20 goals' do
      Charter::MAX_GOALS.times { charter.goals.build(title: 'Goal') }
      expect(charter).to be_valid
    end

    it 'rejects more than 20 goals' do
      (Charter::MAX_GOALS + 1).times { charter.goals.build(title: 'Goal') }
      expect(charter).not_to be_valid
      expect(charter.errors[:goals]).to include("cannot exceed #{Charter::MAX_GOALS} goals per charter")
    end
  end

  describe 'reset charter' do
    it 'defaults reset to false' do
      charter = build(:charter, :solo, user: user)
      expect(charter.reset).to be false
    end

    it 'allows creating a reset charter alongside a non-reset solo charter' do
      create(:charter, :solo, user: user)
      reset_charter = build(:charter, :solo, :reset, user: user)
      expect(reset_charter).to be_valid
    end

    it 'allows creating multiple reset charters for the same user' do
      create(:charter, :solo, :reset, user: user)
      second_reset = build(:charter, :solo, :reset, user: user)
      expect(second_reset).to be_valid
    end

    it 'prevents creating a second non-reset solo charter' do
      create(:charter, :solo, user: user)
      duplicate = build(:charter, :solo, user: user)
      expect(duplicate).not_to be_valid
    end

    it 'returns only reset charters via the reset_charters scope' do
      create(:charter, :solo, user: user)
      reset_charter = create(:charter, :solo, :reset, user: user)
      expect(described_class.reset_charters).to include(reset_charter)
      expect(described_class.reset_charters.count).to eq(1)
    end

    it 'returns only non-reset charters via the non_reset scope' do
      normal_charter = create(:charter, :solo, user: user)
      create(:charter, :solo, :reset, user: user)
      expect(described_class.non_reset).to include(normal_charter)
      expect(described_class.non_reset.count).to eq(1)
    end
  end

  describe 'nested attributes for goals' do
    it 'accepts and creates goals via nested attributes' do
      charter = described_class.create!(
        name: 'Test Charter',
        solo: false,
        group: group,
        goals_attributes: [
          { title: 'First goal' },
          { title: 'Second goal' }
        ]
      )
      expect(charter.goals.count).to eq(2)
    end

    it 'allows destroying goals via nested attributes' do
      charter = create(:charter, :with_goals, group: group, goals_count: 2)
      goal_to_destroy = charter.goals.first

      charter.update!(goals_attributes: [{ id: goal_to_destroy.id, _destroy: '1' }])
      expect(charter.goals.count).to eq(1)
    end
  end
end
