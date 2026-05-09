# frozen_string_literal: true

require 'rails_helper'
require 'cancan/matchers'

RSpec.describe Ability do
  describe 'Admin abilities' do
    subject(:ability) { described_class.new(admin) }

    let(:admin) { create(:user, role: :admin) }

    it 'can manage Groups (Charters)' do
      expect(ability).to be_able_to(:manage, Core::Group)
    end
  end

  describe 'Customer (group owner) abilities' do
    subject(:ability) { described_class.new(owner) }

    let(:owner) { create(:user, :customer) }
    let(:group) { create(:group, owner: owner) }
    let(:other_group) { create(:group) }

    it 'can remove members from owned groups' do
      expect(ability).to be_able_to(:remove_member, group)
    end

    it 'can regenerate invite for owned groups' do
      expect(ability).to be_able_to(:regenerate_invite, group)
    end

    it 'cannot remove members from groups they do not own' do
      expect(ability).not_to be_able_to(:remove_member, other_group)
    end

    it 'cannot regenerate invite for groups they do not own' do
      expect(ability).not_to be_able_to(:regenerate_invite, other_group)
    end

    it 'cannot destroy groups' do
      expect(ability).not_to be_able_to(:destroy, group)
    end
  end
end
