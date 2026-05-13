# frozen_string_literal: true

require_relative 'performance_helper'

# rubocop:disable RSpec/DescribeClass
RSpec.describe 'ScheduleDailyRemindersJob performance', :benchmark do
  before do
    travel_to Time.zone.local(2025, 1, 15, 9, 0, 0)
    create_list(:user, 50, :with_check_in_reminders)
    create_list(:user, 50, :with_charter_reminders)
    create_list(:user, 50, reminder_days: ['Thursday'], reminder_time: '09:00')
    create_list(:user, 50, reminder_days: nil, charter_reminder_days: nil)
  end

  describe '#perform' do
    it 'performs within acceptable time' do
      expect { ScheduleDailyRemindersJob.new.perform }
        .to perform_under(2000).ms
    end

    it 'does not issue excessive queries' do
      expect { ScheduleDailyRemindersJob.new.perform }
        .not_to exceed_query_count(400)
    end
  end
end
# rubocop:enable RSpec/DescribeClass
