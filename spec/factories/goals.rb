# frozen_string_literal: true

# == Schema Information
#
# Table name: goals
#
#  id           :bigint           not null, primary key
#  completed_at :datetime
#  description  :text
#  owner_type   :string           not null
#  status       :boolean          default(FALSE)
#  title        :string
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  owner_id     :bigint           not null
#
# Indexes
#
#  index_goals_on_owner  (owner_type,owner_id)
#
FactoryBot.define do
  factory :goal do
    sequence(:title) { |n| "Goal #{n}" }
    description { 'Goal description' }
    status { false }

    trait :for_charter do
      association :owner, factory: :charter
    end

    trait :completed do
      status { true }
    end
  end
end
