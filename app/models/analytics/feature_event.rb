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

# Records user interactions with features (hovers, shares) for analytics.
module Analytics
  # Records user interactions with features (hovers, shares) for analytics.
  class FeatureEvent < ApplicationRecord
    self.table_name = 'feature_events'

    validates :feature_name, presence: true
    validates :event_type, presence: true
    validates :platform, presence: true, if: -> { event_type == 'share' }
  end
end
