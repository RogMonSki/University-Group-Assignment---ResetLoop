# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ApplicationDecorator do
  let(:model) { build(:interest) }
  let(:decorator) { described_class.new(model) }

  describe '#delegate_all' do
    it 'delegates unknown methods to the wrapped object' do
      expect(decorator.email).to eq(model.email)
      expect(decorator.username).to eq(model.username)
    end
  end

  describe '.collection_decorator_class' do
    it 'returns PaginatingDecorator' do
      expect(described_class.collection_decorator_class).to eq(PaginatingDecorator)
    end
  end
end
