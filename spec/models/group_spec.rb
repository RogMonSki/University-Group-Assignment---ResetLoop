# frozen_string_literal: true

# == Schema Information
#
# Table name: groups
#
#  id           :bigint           not null, primary key
#  invite_token :string
#  name         :string           not null
#  user_count   :integer          default(1), not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  owner_id     :bigint           not null
#
# Indexes
#
#  index_groups_on_invite_token  (invite_token) UNIQUE
#  index_groups_on_owner_id      (owner_id)
#
# Foreign Keys
#
#  fk_rails_...  (owner_id => users.id)
#
require 'rails_helper'

RSpec.describe Group do
  let(:user) { create(:user) }

  it 'is valid with a name and an owner' do
    group = build(:group, owner: user)
    expect(group).to be_valid
  end

  it 'is invalid without a name' do
    group = build(:group, owner: user, name: nil)
    expect(group).not_to be_valid
    expect(group.errors[:name]).to include("can't be blank")
  end

  it 'generates an invite token on create' do
    group = create(:group, owner: user)
    expect(group.invite_token).to be_present
  end

  describe '#member_limit' do
    it 'returns 5 for free plan' do
      group = create(:group, owner: user)
      expect(group.member_limit).to eq(5)
    end

    it 'returns 20 for professional plan' do
      user.user_subscriptions.update!(plan_name: :professional)
      group = create(:group, owner: user)
      expect(group.member_limit).to eq(20)
    end

    it 'returns 100 for enterprise plan' do
      user.user_subscriptions.update!(plan_name: :enterprise)
      group = create(:group, owner: user)
      expect(group.member_limit).to eq(100)
    end
  end

  describe '#full?' do
    it 'returns false when under the limit' do
      group = create(:group, owner: user, user_count: 1)
      expect(group.full?).to be false
    end

    it 'returns true when at the limit' do
      group = create(:group, owner: user, user_count: 5)
      expect(group.full?).to be true
    end
  end

  describe '#member?' do
    let(:group) { create(:group, owner: user) }

    it 'returns true for the owner' do
      expect(group.member?(user)).to be true
    end

    it 'returns true for a group member' do
      member = create(:user)
      create(:group_membership, group: group, user: member)
      expect(group.member?(member)).to be true
    end

    it 'returns false for a non-member' do
      outsider = create(:user)
      expect(group.member?(outsider)).to be false
    end
  end

  describe '#regenerate_invite_token!' do
    it 'changes the invite token' do
      group = create(:group, owner: user)
      old_token = group.invite_token
      group.regenerate_invite_token!
      expect(group.reload.invite_token).not_to eq(old_token)
    end
  end
end
