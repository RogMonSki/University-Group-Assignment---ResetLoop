# frozen_string_literal: true

# == Schema Information
#
# Table name: ahoy_events
#
#  id         :bigint           not null, primary key
#  name       :string
#  properties :jsonb
#  time       :datetime
#  user_id    :bigint
#  visit_id   :bigint
#
# Indexes
#
#  index_ahoy_events_on_name_and_time  (name,time)
#  index_ahoy_events_on_properties     (properties) USING gin
#  index_ahoy_events_on_user_id        (user_id)
#  index_ahoy_events_on_visit_id       (visit_id)
#
FactoryBot.define do
  factory :ahoy_event, class: 'Ahoy::Event' do
    association :visit, factory: :ahoy_visit

    name       { 'Landing Page View' }
    time       { Time.current }
    properties { { 'page' => '/' } }
  end
end
