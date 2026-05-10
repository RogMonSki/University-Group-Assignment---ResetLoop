# frozen_string_literal: true

# == Schema Information
#
# Table name: charters
#
#  id           :bigint           not null, primary key
#  completed_at :datetime
#  name         :string           not null
#  reset        :boolean          default(FALSE), not null
#  solo         :boolean          default(FALSE), not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  group_id     :bigint
#  user_id      :bigint
#
# Indexes
#
#  index_charters_on_completed_at  (completed_at)
#  index_charters_on_group_id      (group_id)
#  index_charters_on_user_id       (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (group_id => groups.id)
#  fk_rails_...  (user_id => users.id)
#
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

    trait :reset do
      reset { true }
    end

    trait :completed_reset do
      reset { true }
      completed_at { Time.current }
    end
  end
end
