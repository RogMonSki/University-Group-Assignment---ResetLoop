# frozen_string_literal: true

FactoryBot.define do
  factory :charter do
    sequence(:name) { |n| "Charter #{n}" }
    solo { false }
    association :group

    trait :solo do
      solo { true }
      group { nil }
      association :user

      name { user ? "#{user.name}'s Charter" : 'Solo Charter' }
    end

    trait :with_goals do
      transient do
        goals_count { 1 }
      end

      after(:create) do |charter, evaluator|
        create_list(:goal, evaluator.goals_count, owner: charter)
      end
    end
  end
end
