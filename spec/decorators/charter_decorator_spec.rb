# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CharterDecorator do
  let(:created_at) { Time.zone.local(2026, 5, 13, 15, 45) }
  let(:charter) { create(:charter, created_at: created_at) }
  let(:decorator) { described_class.new(charter) }

  describe 'progress display' do
    before do
      create(:goal, :completed, owner: charter)
      create(:goal, owner: charter)
    end

    it 'returns completed and total goal counts' do
      expect(decorator.completed_count).to eq(1)
      expect(decorator.total_count).to eq(2)
    end

    it 'delegates to the model progress_percentage' do
      expect(decorator.progress_percentage).to eq(charter.progress_percentage)
    end

    it 'returns progress text and bar style' do
      expect(decorator.progress_text).to eq('1/2 goals completed')
      expect(decorator.progress_bar_style).to eq('width: 50%')
    end

    it 'marks progress as available' do
      expect(decorator.progress_available?).to be true
    end
  end

  describe 'empty progress display' do
    it 'returns the existing empty progress text' do
      expect(decorator.progress_available?).to be false
      expect(decorator.progress_empty_text).to eq('No goals added yet.')
      expect(decorator.progress_percentage).to eq(0)
    end
  end

  describe '#reset_in_progress?' do
    it 'returns true for incomplete reset charters' do
      charter.reset = true
      charter.completed_at = nil
      expect(decorator.reset_in_progress?).to be true
    end

    it 'returns false for completed reset charters' do
      charter.reset = true
      charter.completed_at = Time.current
      expect(decorator.reset_in_progress?).to be false
    end
  end

  describe 'date and label formatting' do
    it 'returns admin created dates using the existing format' do
      expect(decorator.created_date).to eq('May 13, 2026')
    end

    it 'returns completed dates using the existing reset history format' do
      charter.completed_at = Time.zone.local(2026, 5, 14)
      expect(decorator.completed_date).to eq('May 14, 2026')
    end

    it 'returns the existing charter type label' do
      expect(decorator.charter_type_label).to eq('Standard')
      charter.reset = true
      expect(decorator.charter_type_label).to eq('Reset')
    end
  end

  describe '#owner_display_name' do
    it 'returns the existing owner display fallback' do
      charter.user = build(:user, name: nil, email: 'owner@example.com')
      expect(decorator.owner_display_name).to eq('owner@example.com')

      charter.user = nil
      expect(decorator.owner_display_name).to eq('Unknown')
    end
  end
end
