# frozen_string_literal: true

FactoryBot.define do
  factory :user_subscriptions do
    association :user
    plan_name { :free }
    active { true }
    started_at { Time.current }
    expires_at { 1.year.from_now }
  end
end
