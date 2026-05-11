# frozen_string_literal: true

# == Schema Information
#
# Table name: groups
#
#  id                    :bigint           not null, primary key
#  invite_token          :string
#  leader_warnings_count :integer          default(0), not null
#  name                  :string           not null
#  user_count            :integer          default(1), not null
#  created_at            :datetime         not null
#  updated_at            :datetime         not null
#  owner_id              :bigint           not null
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

RSpec.describe Core::Group do
  let(:user) { create(:user) }

  describe 'associations' do
    it 'has many check_ins through members' do
      group = create(:group, owner: user)
      member = create(:user)
      create(:group_membership, group: group, user: member)
      check_in = create(:check_in, user: member, check_in_type: :text)

      expect(group.check_ins).to include(check_in)
    end

    it 'excludes flagged check_ins from scoped query' do
      group = create(:group, owner: user)
      member = create(:user)
      create(:group_membership, group: group, user: member)
      check_in = create(:check_in, user: member, check_in_type: :text, flagged_for_deletion: true)

      expect(group.check_ins.where(flagged_for_deletion: false)).not_to include(check_in)
    end
  end

  it 'is valid with a name and an owner' do
    group = build(:group, owner: user)
    expect(group).to be_valid
  end

  it 'is invalid without a name' do
    group = build(:group, owner: user, name: nil)
    expect(group).not_to be_valid
    expect(group.errors[:name]).to be_present
  end

  it 'is invalid with a blank name' do
    group = build(:group, owner: user, name: '')
    expect(group).not_to be_valid
    expect(group.errors[:name]).to be_present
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

  describe '#warnings_count_for' do
    let(:group) { create(:group, owner: user) }

    it 'returns leader_warnings_count for the owner' do
      group.update_column(:leader_warnings_count, 3)
      expect(group.warnings_count_for(user)).to eq(3)
    end

    it 'returns membership warnings_count for a regular member' do
      member = create(:user)
      create(:group_membership, group: group, user: member, warnings_count: 2)
      expect(group.warnings_count_for(member)).to eq(2)
    end

    it 'returns 0 for a non-member' do
      outsider = create(:user)
      expect(group.warnings_count_for(outsider)).to eq(0)
    end
  end

  describe '#transfer_ownership!' do
    let(:group) { create(:group, owner: user) }

    it 'transfers ownership to the longest-tenured member' do
      new_owner = create(:user)
      create(:group_membership, group: group, user: new_owner, created_at: 1.day.ago)

      group.transfer_ownership!

      expect(group.reload.owner).to eq(new_owner)
    end

    it 'destroys the new owner\'s group_membership' do
      new_owner = create(:user)
      create(:group_membership, group: group, user: new_owner, created_at: 1.day.ago)

      expect do
        group.transfer_ownership!
      end.to change(Core::GroupMembership, :count).by(-1)

      expect(Core::GroupMembership.exists?(group: group, user: new_owner)).to be false
    end

    it 'does nothing when no members exist' do
      expect do
        group.transfer_ownership!
      end.not_to change(group, :owner_id)
    end

    it 'chooses the earliest member when multiple exist' do
      second_owner = create(:user)
      third_owner = create(:user)
      create(:group_membership, group: group, user: second_owner, created_at: 2.days.ago)
      create(:group_membership, group: group, user: third_owner, created_at: 1.day.ago)

      group.transfer_ownership!

      expect(group.reload.owner).to eq(second_owner)
    end
  end
end
