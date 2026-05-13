# frozen_string_literal: true

require_relative 'performance_helper'

# rubocop:disable RSpec/DescribeClass
RSpec.describe 'CheckIn query performance', :benchmark do
  let(:user) { create(:user) }
  let(:charter) { create(:charter, :solo, user: user) }
  let(:goal) { create(:goal, owner: charter) }

  before do
    create_list(:check_in, 50, :text, user: user).each do |ci|
      create(:check_in_goal, check_in: ci, goal: goal)
    end
  end

  describe 'CheckIn.progressive_for_user' do
    it 'performs within acceptable time' do
      expect { CheckIn.progressive_for_user(user, limit: 10) }
        .to perform_under(50).ms
    end

    it 'does not issue excessive queries' do
      expect { CheckIn.progressive_for_user(user, limit: 10) }
        .not_to exceed_query_count(6)
    end
  end

  describe 'CheckIn.for_charter' do
    it 'performs within acceptable time' do
      expect { CheckIn.for_charter(charter, user: user) }
        .to perform_under(30).ms
    end

    it 'does not issue excessive queries' do
      expect { CheckIn.for_charter(charter, user: user) }
        .not_to exceed_query_count(3)
    end
  end
end
# rubocop:enable RSpec/DescribeClass
