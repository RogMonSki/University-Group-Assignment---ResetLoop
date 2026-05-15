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
require 'rails_helper'

RSpec.describe Analytics::FeatureEvent do
  describe 'validations' do
    it 'requires feature_name' do
      event = described_class.new(event_type: 'hover')
      expect(event).not_to be_valid
      expect(event.errors[:feature_name]).to be_present
    end

    it 'requires event_type' do
      event = described_class.new(feature_name: 'Lightning Fast')
      expect(event).not_to be_valid
      expect(event.errors[:event_type]).to be_present
    end

    it 'requires platform for share events' do
      event = described_class.new(feature_name: 'Lightning Fast', event_type: 'share')
      expect(event).not_to be_valid
      expect(event.errors[:platform]).to be_present
    end

    it 'does not require platform for hover events' do
      event = described_class.new(feature_name: 'Lightning Fast', event_type: 'hover')
      expect(event).to be_valid
    end
  end
end
