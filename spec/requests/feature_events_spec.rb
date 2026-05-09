# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Feature Events' do
  describe 'POST /feature_events' do
    context 'with hover event' do
      let(:hover_params) do
        {
          feature_name: 'Lightning Fast',
          event_type: 'hover',
          duration: 2500
        }
      end

      it 'creates a feature hover event' do
        expect do
          post feature_events_path, params: hover_params
        end.to change(Analytics::FeatureEvent, :count).by(1)

        expect(response).to have_http_status(:ok)
        event = Analytics::FeatureEvent.last
        expect(event.feature_name).to eq('Lightning Fast')
        expect(event.event_type).to eq('hover')
        expect(event.duration).to eq(2500)
      end
    end

    context 'with share event' do
      let(:share_params) do
        {
          feature_name: 'Reset Mechanic',
          event_type: 'share',
          platform: 'LinkedIn'
        }
      end

      it 'creates a feature share event' do
        expect do
          post feature_events_path, params: share_params
        end.to change(Analytics::FeatureEvent, :count).by(1)

        expect(response).to have_http_status(:ok)
        event = Analytics::FeatureEvent.last
        expect(event.feature_name).to eq('Reset Mechanic')
        expect(event.event_type).to eq('share')
        expect(event.platform).to eq('LinkedIn')
      end
    end

    context 'with invalid params (missing feature_name)' do
      it 'returns unprocessable entity' do
        post feature_events_path, params: { event_type: 'hover' }
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context 'when not logged in' do
      it 'allows creating feature events' do
        expect do
          post feature_events_path, params: {
            feature_name: 'Diary Mode',
            event_type: 'hover',
            duration: 3000
          }
        end.to change(Analytics::FeatureEvent, :count).by(1)

        expect(response).to have_http_status(:ok)
      end
    end
  end
end
