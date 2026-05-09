# frozen_string_literal: true

# == Schema Information
#
# Table name: user_subscriptions
#
#  id         :bigint           not null, primary key
#  active     :boolean          default(TRUE), not null
#  expires_at :datetime         not null
#  plan_name  :integer          default("free"), not null
#  started_at :datetime         not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :bigint           not null
#
# Indexes
#
#  index_user_subscriptions_on_user_id  (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
require 'rails_helper'

RSpec.describe UserSubscriptions do
  describe '#retention_days' do
    it 'returns 7 for the free plan' do
      subscription = build(:user_subscriptions, plan_name: :free)
      expect(subscription.retention_days).to eq(7)
    end

    it 'returns 90 for the professional plan' do
      subscription = build(:user_subscriptions, plan_name: :professional)
      expect(subscription.retention_days).to eq(90)
    end

    it 'returns 365 for the enterprise plan' do
      subscription = build(:user_subscriptions, plan_name: :enterprise)
      expect(subscription.retention_days).to eq(365)
    end
  end

  describe '.MAX_RETENTION_DAYS' do
    it 'equals 365' do
      expect(described_class::MAX_RETENTION_DAYS).to eq(365)
    end

    it 'matches the largest retention value across all plans' do
      expect(described_class::MAX_RETENTION_DAYS).to eq(described_class::RETENTION_DAYS.values.max)
    end
  end
end
