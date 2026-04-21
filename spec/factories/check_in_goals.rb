# frozen_string_literal: true

FactoryBot.define do
  factory :check_in_goal do
    association :check_in, factory: %i[check_in text]
    association :goal, :for_group
  end
end
