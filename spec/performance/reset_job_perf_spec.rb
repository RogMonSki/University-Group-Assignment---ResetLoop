# frozen_string_literal: true

require_relative 'performance_helper'

# rubocop:disable RSpec/DescribeClass
RSpec.describe 'ScheduleResetRemindersJob performance', :benchmark do
  before do
    create_list(:user, 20, :inactive_for_reset)
    create_list(:user, 10, :reset_flagged)
    create_list(:user, 5, :reactivable)
  end

  describe '#perform' do
    it 'performs within acceptable time' do
      job = ScheduleResetRemindersJob.new
      expect { job.perform }
        .to perform_under(500).ms
    end

    it 'does not issue excessive queries' do
      job = ScheduleResetRemindersJob.new
      expect { job.perform }
        .not_to exceed_query_count(80)
    end
  end
end
# rubocop:enable RSpec/DescribeClass
