# frozen_string_literal: true

# == Schema Information
#
# Table name: page_visits
#
#  id         :bigint           not null, primary key
#  ip_address :string
#  page_url   :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :integer
#
module Analytics
  # Tracks page visits with optional user association for analytics.
  class PageVisit < ApplicationRecord
    self.table_name = 'page_visits'

    belongs_to :user, optional: true

    def self.analytics
      where(created_at: 1.week.ago..)
        .pluck(:created_at)
        .map(&:to_date)
        .tally
        .sort
        .to_h
        .transform_keys { |date| date.strftime('%y-%m-%d') }
    end
  end
end
