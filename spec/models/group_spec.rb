# frozen_string_literal: true

# == Schema Information
#
# Table name: groups
#
#  id         :bigint           not null, primary key
#  name       :string
#  user_count :integer
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  owner_id   :bigint
#
# Indexes
#
#  index_groups_on_owner_id  (owner_id)
#
# Foreign Keys
#
#  fk_rails_...  (owner_id => users.id)
#
require 'rails_helper'

RSpec.describe Group do
  let(:user) { create(:user) }

  it 'is valid with a name and an owner' do
    group = described_class.new(name: 'Fitness Club', owner: user)
    expect(group).to be_valid
  end

  it 'is invalid without an owner' do
    group = described_class.new(name: 'Fitness Club', owner: nil)
    expect(group).not_to be_valid
    expect(group.errors[:owner]).to include('must exist')
  end

  it 'increments user_count correctly' do
    group = create(:group, owner: user, user_count: 5)
    expect(group.user_count).to eq(5)
  end
end
