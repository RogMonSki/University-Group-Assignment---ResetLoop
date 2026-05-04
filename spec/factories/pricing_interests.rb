# frozen_string_literal: true

# == Schema Information
#
# Table name: pricing_interests
#
#  id         :bigint           not null, primary key
#  ip_address :string
#  plan       :string
#  user_agent :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_pricing_interests_on_created_at  (created_at)
#  index_pricing_interests_on_plan        (plan)
#
FactoryBot.define do
  factory :pricing_interest, class: 'Analytics::PricingInterest' do
    plan { 'free' }
    ip_address { '127.0.0.1' }
    user_agent { 'RSpec Browser' }
  end
end
