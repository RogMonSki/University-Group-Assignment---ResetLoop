# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ApplicationHelper, type: :helper do
  describe '#role_badge_class' do
    it 'returns bg-danger for admin role' do
      expect(helper.role_badge_class('admin')).to eq('bg-danger')
    end

    it 'returns bg-danger for admin role as symbol' do
      expect(helper.role_badge_class(:admin)).to eq('bg-danger')
    end

    it 'returns bg-warning text-dark for manager role' do
      expect(helper.role_badge_class('manager')).to eq('bg-warning text-dark')
    end

    it 'returns bg-warning text-dark for manager role as symbol' do
      expect(helper.role_badge_class(:manager)).to eq('bg-warning text-dark')
    end

    it 'returns bg-info for customer role' do
      expect(helper.role_badge_class('customer')).to eq('bg-info')
    end

    it 'returns bg-info for customer role as symbol' do
      expect(helper.role_badge_class(:customer)).to eq('bg-info')
    end

    it 'returns bg-secondary for unknown role' do
      expect(helper.role_badge_class('unknown')).to eq('bg-secondary')
    end

    it 'returns bg-secondary for nil role' do
      expect(helper.role_badge_class(nil)).to eq('bg-secondary')
    end

    it 'returns bg-secondary for empty string role' do
      expect(helper.role_badge_class('')).to eq('bg-secondary')
    end
  end
end
