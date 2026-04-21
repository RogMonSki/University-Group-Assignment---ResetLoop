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
FactoryBot.define do
  factory :group do
    sequence(:name) { |n| "Group #{n}" }
    user_count { 1 }
    association :owner, factory: :user

    trait :charter do
      transient do
        goals_count { 1 }
      end

      after(:create) do |group, evaluator|
        create_list(:goal, evaluator.goals_count, owner: group)
      end
    end

    trait :solo_charter do
      name { "#{owner.name}'s Charter" }
    end

    trait :max_goals do
      after(:create) do |group|
        create_list(:goal, Group::MAX_GOALS, owner: group)
      end
    end
  end
end
