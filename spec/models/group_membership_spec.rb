# frozen_string_literal: true

# == Schema Information
#
# Table name: group_memberships
#
#  id             :bigint           not null, primary key
#  warnings_count :integer          default(0), not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  group_id       :bigint           not null
#  user_id        :bigint           not null
#
# Indexes
#
#  index_group_memberships_on_group_id              (group_id)
#  index_group_memberships_on_group_id_and_user_id  (group_id,user_id) UNIQUE
#  index_group_memberships_on_user_id               (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (group_id => groups.id)
#  fk_rails_...  (user_id => users.id)
#
require 'rails_helper'

RSpec.describe Core::GroupMembership do
  let(:leader) { create(:user) }
  let(:group) { create(:group, owner: leader) }

  describe 'Core::GroupMembership' do
    it 'increments user_count when a member joins' do
      expect do
        member = create(:user)
        create(:group_membership, group: group, user: member)
      end.to change { group.reload.user_count }.by(1)
    end

    it 'decrements user_count when a member leaves' do
      member = create(:user)
      membership = create(:group_membership, group: group, user: member)
      expect { membership.destroy }.to change { group.reload.user_count }.by(-1)
    end

    it 'prevents adding the group owner as a member' do
      membership = build(:group_membership, group: group, user: leader)
      expect(membership).not_to be_valid
      expect(membership.errors[:base]).to include('The group owner is already counted as a member.')
    end

    it 'prevents duplicate memberships' do
      member = create(:user)
      create(:group_membership, group: group, user: member)
      duplicate = build(:group_membership, group: group, user: member)
      expect(duplicate).not_to be_valid
    end

    it 'prevents joining a full group' do
      group.update!(user_count: group.member_limit)
      outsider = create(:user)
      membership = build(:group_membership, group: group, user: outsider)
      expect(membership).not_to be_valid
      expect(membership.errors[:base]).to include(a_string_matching(/member limit/))
    end
  end
end
