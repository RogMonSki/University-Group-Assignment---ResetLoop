# frozen_string_literal: true

require_relative 'performance_helper'

# rubocop:disable RSpec/DescribeClass
RSpec.describe 'User streak performance', :benchmark do
  let(:user) { create(:user) }

  before do
    (0..29).each do |days_ago|
      create(:check_in, :text, user: user, created_at: days_ago.days.ago)
    end
  end

  describe 'User#current_streak' do
    it 'performs within acceptable time' do
      expect { user.reload.current_streak }
        .to perform_under(100).ms
    end

    it 'does not issue excessive queries' do
      expect { user.reload.current_streak }
        .not_to exceed_query_count(38)
    end
  end

  describe 'User#longest_streak' do
    it 'performs within acceptable time' do
      expect { user.reload.longest_streak }
        .to perform_under(50).ms
    end

    it 'does not issue excessive queries' do
      expect { user.reload.longest_streak }
        .not_to exceed_query_count(3)
    end
  end
end
# rubocop:enable RSpec/DescribeClass
