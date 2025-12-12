# frozen_string_literal: true

# == Schema Information
#
# Table name: feature_events
#
#  id           :bigint           not null, primary key
#  duration     :integer
#  event_type   :string
#  feature_name :string
#  platform     :string
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#
FactoryBot.define do
  factory :feature_event do
    feature_name { 'MyString' }
    event_type { 'MyString' }
    duration { 1 }
  end
end
