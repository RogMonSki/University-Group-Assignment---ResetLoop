# frozen_string_literal: true

require 'rails_helper'
require 'cancan/matchers'

RSpec.describe Ability do
  describe 'Admin abilities' do
    subject(:ability) { described_class.new(admin) }

    let(:admin) { create(:user, role: :admin) }

    it 'can manage Groups (Charters)' do
      expect(ability).to be_able_to(:manage, Core::Group)
    end
  end
end
