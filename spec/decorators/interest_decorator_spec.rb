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
    it 'inherits from Draper::Decorator' do
      expect(described_class).to be < Draper::Decorator
    end
  end
end
