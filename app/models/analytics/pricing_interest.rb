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
module Analytics
  # Records pricing plan interest from visitors for analytics.
  class PricingInterest < ApplicationRecord
    self.table_name = 'pricing_interests'

    PLANS = %w[free professional enterprise].freeze

    validates :plan,
              presence: true,
              inclusion: { in: PLANS }
  end
end
