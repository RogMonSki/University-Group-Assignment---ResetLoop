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

require 'rails_helper'

RSpec.describe PricingInterest, type: :model do
  describe 'validations' do
    it 'is valid with a supported plan' do
      interest = build(:pricing_interest, plan: 'free')

      expect(interest).to be_valid
    end

    it 'is invalid without a plan' do
      interest = build(:pricing_interest, plan: nil)

      expect(interest).not_to be_valid
      expect(interest.errors[:plan]).to be_present
    end

    it 'is invalid with an unsupported plan' do
      interest = build(:pricing_interest, plan: 'gold')

      expect(interest).not_to be_valid
      expect(interest.errors[:plan]).to be_present
    end
  end

  describe 'PLANS constant' do
    it 'includes the expected plans' do
      expect(described_class::PLANS).to match_array(%w[free professional enterprise])
    end
  end
end
