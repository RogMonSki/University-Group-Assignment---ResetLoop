class PricingInterest < ApplicationRecord
  PLANS = %w[free professional enterprise].freeze

  validates :plan,
            presence: true,
            inclusion: { in: PLANS }
end
