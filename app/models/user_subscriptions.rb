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
class UserSubscriptions < ApplicationRecord
  belongs_to :user
  before_create :set_subscription_expiration

  RETENTION_DAYS = { 'free' => 7, 'professional' => 90, 'enterprise' => 365 }.freeze
  MAX_RETENTION_DAYS = RETENTION_DAYS.values.max

  enum :plan_name, { free: 0, professional: 1, enterprise: 2 }

  def retention_days
    RETENTION_DAYS[plan_name]
  end

  private

  def set_subscription_expiration
    self.started_at ||= Time.current
    self.expires_at ||= 1.year.from_now if free?
    self.expires_at ||= 1.month.from_now unless free?
  end
end
