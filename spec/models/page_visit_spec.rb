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
require 'rails_helper'

RSpec.describe Analytics::PageVisit do
  let(:user) { create(:user, :customer) }

  describe 'associations' do
    it 'optionally belongs to a user' do
      visit_with_user = described_class.create!(user: user, page_url: '/', ip_address: '127.0.0.1')
      expect(visit_with_user.user).to eq(user)

      visit_without_user = described_class.create!(page_url: '/', ip_address: '127.0.0.1')
      expect(visit_without_user.user).to be_nil
    end
  end

  describe 'attributes' do
    it 'stores page_url correctly' do
      visit = described_class.create!(page_url: '/home', ip_address: '127.0.0.1')
      expect(visit.page_url).to eq('/home')
    end

    it 'stores ip_address correctly' do
      visit = described_class.create!(page_url: '/', ip_address: '192.168.1.100')
      expect(visit.ip_address).to eq('192.168.1.100')
    end
  end

  describe '.analytics' do
    before do
      # Create visits over the past week
      described_class.create!(page_url: '/', ip_address: '127.0.0.1', created_at: 1.day.ago)
      described_class.create!(page_url: '/', ip_address: '127.0.0.2', created_at: 1.day.ago)
      described_class.create!(page_url: '/', ip_address: '127.0.0.3', created_at: 2.days.ago)
      described_class.create!(page_url: '/', ip_address: '127.0.0.4', created_at: 3.days.ago)
      # Create a visit older than 1 week (should not be included)
      described_class.create!(page_url: '/', ip_address: '127.0.0.5', created_at: 10.days.ago)
    end

    it 'returns visits grouped by date' do
      analytics = described_class.analytics
      expect(analytics).to be_a(Hash)
    end

    it 'only includes visits from the last week' do
      analytics = described_class.analytics
      # Should have entries for 1, 2, and 3 days ago, but not 10 days ago
      expect(analytics.values.sum).to eq(4)
    end

    it 'counts visits per day correctly' do
      analytics = described_class.analytics
      one_day_ago_key = 1.day.ago.strftime('%y-%m-%d')
      expect(analytics[one_day_ago_key]).to eq(2)
    end

    it 'formats dates correctly' do
      analytics = described_class.analytics
      analytics.each_key do |key|
        expect(key).to match(/\d{2}-\d{2}-\d{2}/)
      end
    end

    it 'returns results sorted by date' do
      analytics = described_class.analytics
      keys = analytics.keys
      expect(keys).to eq(keys.sort)
    end
  end
end
