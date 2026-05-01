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
FactoryBot.define do
  factory :group, class: 'Core::Group' do
    sequence(:name) { |n| "Group #{n}" }
    association :owner, factory: :user

    trait :with_charter do
      after(:create) do |group|
        create(:charter, group: group, solo: false)
      end
    end

    trait :with_members do
      transient do
        members_count { 2 }
      end

      after(:create) do |group, evaluator|
        evaluator.members_count.times do
          user = create(:user)
          create(:group_membership, group: group, user: user)
        end
      end
    end
  end

  factory :group_membership, class: 'Core::GroupMembership' do
    association :group
    association :user
  end
end
