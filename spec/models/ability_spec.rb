require 'rails_helper'
require 'cancan/matchers'

RSpec.describe Ability, type: :model do
  describe 'Admin abilities' do
    let(:admin) { create(:user, role: :admin) }
    subject(:ability) { described_class.new(admin) }

    it 'can manage Groups (Charters)' do
      expect(ability).to be_able_to(:manage, Group)
    end
  end
end