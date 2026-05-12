# frozen_string_literal: true

require_relative 'performance_helper'

# rubocop:disable RSpec/DescribeClass
RSpec.describe 'User purge performance', :benchmark do
  let(:user) { create(:user) }

  before do
    create_list(:check_in, 30, :text, user: user, created_at: 400.days.ago)
    create_list(:check_in, 20, :text, user: user, created_at: 1.day.ago)
  end

  describe '#purge_expired_check_ins' do
    it 'performs within acceptable time' do
      expect { user.reload.purge_expired_check_ins }
        .to perform_under(500).ms
    end

    it 'does not issue excessive queries' do
      expect { user.reload.purge_expired_check_ins }
        .not_to exceed_query_count(150)
    end
  end
end
# rubocop:enable RSpec/DescribeClass
