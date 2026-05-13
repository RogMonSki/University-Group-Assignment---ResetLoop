# frozen_string_literal: true

require_relative 'performance_helper'

# rubocop:disable RSpec/DescribeClass
RSpec.describe 'User scope performance', :benchmark do
  before do
    create_list(:user, 50).each do |u|
      create(:check_in, :text, user: u, created_at: 1.hour.ago)
    end
    create_list(:user, 50)
  end

  describe 'User.active_customers' do
    it 'performs within acceptable time' do
      expect { User.active_customers.to_a }
        .to perform_under(100).ms
    end

    it 'does not issue excessive queries' do
      expect { User.active_customers.to_a }
        .not_to exceed_query_count(2)
    end
  end
end
# rubocop:enable RSpec/DescribeClass
