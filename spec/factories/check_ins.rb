# frozen_string_literal: true

# == Schema Information
#
# Table name: check_ins
#
#  id            :bigint           not null, primary key
#  caption       :text
#  check_in_type :integer          default("text"), not null
#  tags          :string
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  goal_id       :bigint
#  user_id       :bigint           not null
#
# Indexes
#
#  index_check_ins_on_check_in_type  (check_in_type)
#  index_check_ins_on_created_at     (created_at)
#  index_check_ins_on_goal_id        (goal_id)
#  index_check_ins_on_user_id        (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (goal_id => goals.id)
#  fk_rails_...  (user_id => users.id)
#
FactoryBot.define do
  factory :check_in do
    user { association :user, :customer }
    check_in_type { :video }
    caption { 'My video check-in' }

    trait :video do
      check_in_type { :video }
    end

    trait :text do
      check_in_type { :text }
    end

    trait :photo do
      check_in_type { :photo }
    end

    trait :voice do
      check_in_type { :voice }
    end

    trait :with_video do
      after(:build) do |check_in|
        check_in.media.attach(
          io: Rails.root.join('spec/factories/files/sample_video.mp4').open,
          filename: 'sample_video.mp4',
          content_type: 'video/mp4'
        )
      end
    end
    trait :with_photo do
      check_in_type { 'photo' }
      after(:build) do |check_in|
        check_in.media.attach(
          io: Rails.root.join('spec/factories/files/test_image.jpg').open,
          filename: 'test_image.jpg',
          content_type: 'image/jpeg'
        )
      end
    end
    trait :with_tag do
      tags { 'Gym, Morning Routine, Health' }
    end

    trait :with_audio do
      after(:build) do |check_in|
        check_in.media.attach(
          io: Rails.root.join('spec/factories/files/sample_audio.webm').open,
          filename: 'sample_audio.webm',
          content_type: 'audio/webm'
        )
      end
    end

    trait :without_caption do
      caption { nil }
    end
  end
end
