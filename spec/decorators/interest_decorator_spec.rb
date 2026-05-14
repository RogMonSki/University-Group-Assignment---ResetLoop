# frozen_string_literal: true

require 'rails_helper'

RSpec.describe InterestDecorator do
  let(:interest) { create(:interest, email: 'test@example.com', username: 'testuser') }
  let(:decorator) { described_class.new(interest) }

  describe '#delegate_all' do
    it 'delegates unknown methods to the wrapped interest' do
      expect(decorator.email).to eq('test@example.com')
      expect(decorator.username).to eq('testuser')
    end
  end

  describe 'class configuration' do
    it 'inherits from ApplicationDecorator' do
      expect(described_class).to be < ApplicationDecorator
    end

    it 'supports Draper inference for namespaced interests' do
      expect(interest.decorate).to be_a(Content::InterestDecorator)
    end
  end

  describe '#display_name' do
    it 'returns the username when present' do
      expect(decorator.display_name).to eq('testuser')
    end

    it 'returns the existing fallback when username is blank' do
      interest.username = ''
      expect(decorator.display_name).to eq('No name')
    end
  end

  describe '#display_email' do
    it 'returns the email when present' do
      expect(decorator.display_email).to eq('test@example.com')
    end

    it 'returns the existing fallback when email is blank' do
      interest.email = ''
      expect(decorator.display_email).to eq('No email')
    end
  end

  describe '#details_preview' do
    it 'truncates details to the existing registration list length' do
      interest.details = 'A long registration detail value that should be shortened in the admin card'
      expect(decorator.details_preview).to eq(ActionController::Base.helpers.truncate(interest.details, length: 50))
    end
  end

  describe '#submitted_ago' do
    it 'appends the existing ago suffix to the helper output' do
      allow(decorator.h).to receive(:time_ago_in_words).with(interest.created_at).and_return('5 minutes')
      expect(decorator.submitted_ago).to eq('5 minutes ago')
    end
  end

  describe '#journey_name' do
    it 'returns the username when present' do
      expect(decorator.journey_name).to eq('testuser')
    end

    it 'returns the existing journey fallback when username is nil' do
      interest.username = nil
      expect(decorator.journey_name).to eq('Unknown User')
    end
  end
end
