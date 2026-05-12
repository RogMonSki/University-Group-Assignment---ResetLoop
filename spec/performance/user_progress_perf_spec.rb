# frozen_string_literal: true

require_relative 'performance_helper'

# rubocop:disable RSpec/DescribeClass
RSpec.describe 'UserProgress performance', :benchmark do
  let(:user) { create(:user) }

  before do
    5.times do
      group = create(:group, :with_charter)
      create(:group_membership, user: user, group: group)
      create_list(:goal, 5, :completed, owner: group.charter)
      create_list(:goal, 5, owner: group.charter, status: false)
    end
  end

  describe '#overall_completion_rate' do
    it 'performs within acceptable time' do
      expect { user.reload.overall_completion_rate }
        .to perform_under(50).ms
    end

    it 'does not issue excessive queries' do
      expect { user.reload.overall_completion_rate }
        .not_to exceed_query_count(25)
    end
  end

  describe '#goals_completed_this_week' do
    it 'performs within acceptable time' do
      expect { user.reload.goals_completed_this_week }
        .to perform_under(30).ms
    end

    it 'does not issue excessive queries' do
      expect { user.reload.goals_completed_this_week }
        .not_to exceed_query_count(12)
    end
  end
end
# rubocop:enable RSpec/DescribeClass
