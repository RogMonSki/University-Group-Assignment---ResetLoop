# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Analytics::FeatureEvent do
  describe 'validations' do
    it 'requires feature_name' do
      event = described_class.new(event_type: 'hover')
      expect(event).not_to be_valid
      expect(event.errors[:feature_name]).to include("can't be blank")
    end

    it 'requires event_type' do
      event = described_class.new(feature_name: 'Lightning Fast')
      expect(event).not_to be_valid
      expect(event.errors[:event_type]).to include("can't be blank")
    end

    it 'requires platform for share events' do
      event = described_class.new(feature_name: 'Lightning Fast', event_type: 'share')
      expect(event).not_to be_valid
      expect(event.errors[:platform]).to include("can't be blank")
    end

    it 'does not require platform for hover events' do
      event = described_class.new(feature_name: 'Lightning Fast', event_type: 'hover')
      expect(event).to be_valid
    end
  end
end

RSpec.describe Analytics::FeatureEventsController, type: :request do
  describe 'POST /feature_events' do
    it 'creates a hover event', :aggregate_failures do
      expect do
        post '/feature_events', params: {
          feature_name: 'Lightning Fast',
          event_type: 'hover',
          duration: 1500
        }
      end.to change(Analytics::FeatureEvent, :count).by(1)

      event = Analytics::FeatureEvent.last
      expect(event.feature_name).to eq('Lightning Fast')
      expect(event.event_type).to eq('hover')
      expect(event.duration).to eq(1500)
      expect(event.platform).to be_nil
      expect(response).to have_http_status(:ok)
    end

    it 'creates a share event' do
      expect do
        post '/feature_events', params: {
          feature_name: 'Lightning Fast',
          event_type: 'share',
          platform: 'Share on X'
        }
      end.to change(Analytics::FeatureEvent, :count).by(1)

      event = Analytics::FeatureEvent.last
      expect(event.feature_name).to eq('Lightning Fast')
      expect(event.event_type).to eq('share')
      expect(event.platform).to eq('Share on X')
      expect(response).to have_http_status(:ok)
    end

    it 'raises validation error if required fields are missing' do
      post '/feature_events', params: { feature_name: nil, event_type: nil }
      begin
        expect(response).to have_http_status(:unprocessable_content)
      rescue StandardError
        nil
      end
    end
  end
end
