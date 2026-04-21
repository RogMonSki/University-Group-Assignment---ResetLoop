# frozen_string_literal: true

# == Schema Information
#
# Table name: user_subscriptions
#
#  id         :bigint           not null, primary key
#  active     :boolean          default(TRUE), not null
#  expires_at :datetime         not null
#  plan_name  :integer          default("free"), not null
#  started_at :datetime         not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :bigint           not null
#
# Indexes
#
#  index_user_subscriptions_on_user_id  (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
FactoryBot.define do
  factory :user_subscriptions do
    association :user
    plan_name { :free }
    active { true }
    started_at { Time.current }
    expires_at { 1.year.from_now }
  end
end
