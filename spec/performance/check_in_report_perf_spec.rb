# frozen_string_literal: true

require_relative 'performance_helper'

# rubocop:disable RSpec/DescribeClass
RSpec.describe 'CheckIn report performance', :benchmark do
  let(:user) { create(:user) }
  let(:check_in) { create(:check_in, :text) }

  describe 'CheckIn#report!' do
    it 'performs within acceptable time' do
      expect { check_in.report!(user) }
        .to perform_under(10).ms
    end

    it 'does not issue excessive queries' do
      expect { check_in.report!(user) }
        .not_to exceed_query_count(15)
    end
  end

  describe 'PurgeFlaggedCheckInsJob' do
    let(:flagged_check_in) { create(:check_in, :text, flagged_for_deletion: true, updated_at: 25.hours.ago) }

    it 'performs within acceptable time' do
      expect { PurgeFlaggedCheckInsJob.new.perform(flagged_check_in.id) }
        .to perform_under(10).ms
    end

    it 'does not issue excessive queries' do
      expect { PurgeFlaggedCheckInsJob.new.perform(flagged_check_in.id) }
        .not_to exceed_query_count(13)
    end
  end
end
# rubocop:enable RSpec/DescribeClass
