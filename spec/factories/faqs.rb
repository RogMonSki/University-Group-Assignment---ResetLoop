# frozen_string_literal: true

# == Schema Information
#
# Table name: faq
#
#  id       :bigint           not null, primary key
#  answer   :text             default("")
#  clicks   :integer          default(0)
#  email    :string           not null
#  question :text             not null
#  visible  :boolean          default(TRUE)
#
FactoryBot.define do
  factory :faq, class: 'Content::Faq' do
    sequence(:email) { |n| "user#{n}@example.com" }
    sequence(:question) { |n| "Sample question #{n}?" }
    answer { '' }
    visible { false }
    clicks { 0 }

    trait :published do
      visible { true }
    end
  end
end
