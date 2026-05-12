# frozen_string_literal: true

require 'rails_helper'

RSpec.describe PaginatingDecorator do
  describe 'initialization' do
    it 'inherits from Draper::CollectionDecorator' do
      expect(described_class).to be < Draper::CollectionDecorator
    end

    it 'includes Draper::AutomaticDelegation' do
      expect(described_class.included_modules).to include(Draper::AutomaticDelegation)
    end
  end
end
