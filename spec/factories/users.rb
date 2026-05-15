# frozen_string_literal: true

# == Schema Information
#
# Table name: users
#
#  id                     :bigint           not null, primary key
#  banned                 :boolean
#  charter_reminder_days  :text
#  charter_reminder_time  :time             default(2000-01-01 09:00:00.000000000 GMT +00:00)
#  current_sign_in_at     :datetime
#  current_sign_in_ip     :string
#  email                  :string           default(""), not null
#  encrypted_password     :string           default(""), not null
#  failed_attempts        :integer          default(0), not null
#  last_sign_in_at        :datetime
#  last_sign_in_ip        :string
#  locked_at              :datetime
#  name                   :string
#  remember_created_at    :datetime
#  reminder_days          :text
#  reminder_time          :time             default(2000-01-01 09:00:00.000000000 GMT +00:00)
#  reset_flag             :boolean          default(FALSE)
#  reset_password_sent_at :datetime
#  reset_password_token   :string
#  reset_reminder_sent_at :datetime
#  role                   :integer          default("customer"), not null
#  sign_in_count          :integer          default(0), not null
#  tutorial_completed_at  :datetime
<<<<<<< HEAD
#  tutorial_seen          :boolean          default(FALSE), not null
=======
>>>>>>> 212949cf54f1124c960b668e623c42525f681332
#  unlock_token           :string
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  ahoy_visit_id          :bigint
#  user_subscriptions_id  :bigint
#
# Indexes
#
#  index_users_on_ahoy_visit_id           (ahoy_visit_id)
#  index_users_on_email                   (email) UNIQUE
#  index_users_on_reset_flag_and_sent_at  (reset_flag,reset_reminder_sent_at)
#  index_users_on_reset_flag_true         (reset_flag) WHERE (reset_flag = true)
#  index_users_on_reset_password_token    (reset_password_token) UNIQUE
#  index_users_on_user_subscriptions_id   (user_subscriptions_id)
#
# Foreign Keys
#
#  fk_rails_...  (ahoy_visit_id => ahoy_visits.id)
#  fk_rails_...  (user_subscriptions_id => user_subscriptions.id)
#

FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    sequence(:name) { |n| "User #{n}" }
    password { 'password12345' }
    password_confirmation { 'password12345' }

    trait :tutorial_completed do
      tutorial_completed_at { Time.current }
    end

    trait :admin do
      role { :admin }
    end

    trait :manager do
      role { :manager }
    end

    trait :customer do
      role { :customer }
    end

    trait :banned do
      banned { true }
    end

    trait :inactive_for_reset do
      last_sign_in_at { 8.days.ago }
      current_sign_in_at { 8.days.ago }
      reset_flag { false }
    end

    trait :reset_flagged do
      reset_flag { true }
      reset_reminder_sent_at { 8.days.ago }
      last_sign_in_at { 10.days.ago }
      current_sign_in_at { 10.days.ago }
    end

    trait :reactivable do
      reset_flag { true }
      current_sign_in_at { 1.day.ago }
    end

    trait :with_check_in_reminders do
      reminder_days { ['Wednesday'] }
      reminder_time { Time.zone.parse('09:00') }
    end

    trait :with_charter_reminders do
      charter_reminder_days { ['Wednesday'] }
      charter_reminder_time { Time.zone.parse('10:00') }
    end
  end
end
