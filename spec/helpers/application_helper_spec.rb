# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ApplicationHelper do
  describe '#role_badge_class' do
    let(:expected_mapping) do
      {
        admin: 'bg-danger',
        manager: 'bg-warning text-dark',
        customer: 'bg-info'
      }
    end

    it 'returns the correct class for each role given as string or symbol' do
      expected_mapping.each do |role, klass|
        expect(helper.role_badge_class(role.to_s)).to eq(klass)
        expect(helper.role_badge_class(role)).to eq(klass)
      end
    end

    it 'returns secondary class for unknown roles' do
      expect(helper.role_badge_class('unknown')).to eq('bg-secondary')
    end

    it 'returns secondary class for nil' do
      expect(helper.role_badge_class(nil)).to eq('bg-secondary')
    end

    it 'returns secondary class for empty string' do
      expect(helper.role_badge_class('')).to eq('bg-secondary')
    end
  end
end
