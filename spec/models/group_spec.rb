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
  describe 'scopes' do
    describe '.solo_charters' do
      it 'includes groups whose name ends with "\'s Charter"' do
        charter = create(:group, :solo_charter)
        expect(described_class.solo_charters).to include(charter)
      end

      it 'excludes groups with other names' do
        group = create(:group, name: 'Team Alpha')
        expect(described_class.solo_charters).not_to include(group)
      end
    end

    describe '.this_week' do
      it 'includes groups created this week' do
        group = create(:group, created_at: Time.current)
        expect(described_class.this_week).to include(group)
      end

      it 'excludes groups created in a previous week' do
        old_group = create(:group, created_at: 2.weeks.ago)
        expect(described_class.this_week).not_to include(old_group)
      end
    end

    describe '.this_month' do
      it 'includes groups created this month' do
        group = create(:group, created_at: Time.current)
        expect(described_class.this_month).to include(group)
      end

      it 'excludes groups created in a previous month' do
        old_group = create(:group, created_at: 2.months.ago)
        expect(described_class.this_month).not_to include(old_group)
      end
    end
  end
end
