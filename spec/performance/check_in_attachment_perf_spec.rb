# frozen_string_literal: true

require_relative 'performance_helper'

# rubocop:disable RSpec/DescribeClass
RSpec.describe 'CheckIn attachment performance', :benchmark do
  let(:user) { create(:user, :customer) }

  describe 'creating a photo check-in with media' do
    it 'performs within acceptable time' do
      check_in = build(:check_in, :with_photo, user: user)
      expect { check_in.save! }
        .to perform_under(50).ms
    end

    it 'does not issue excessive queries' do
      check_in = build(:check_in, :with_photo, user: user)
      expect { check_in.save! }
        .not_to exceed_query_count(10)
    end
  end

  describe 'creating a video check-in with media' do
    it 'performs within acceptable time' do
      check_in = build(:check_in, :with_video, user: user)
      expect { check_in.save! }
        .to perform_under(50).ms
    end

    it 'does not issue excessive queries' do
      check_in = build(:check_in, :with_video, user: user)
      expect { check_in.save! }
        .not_to exceed_query_count(10)
    end
  end

  describe 'creating a voice check-in with media' do
    it 'performs within acceptable time' do
      check_in = build(:check_in, :voice, :with_audio, user: user)
      expect { check_in.save! }
        .to perform_under(50).ms
    end

    it 'does not issue excessive queries' do
      check_in = build(:check_in, :voice, :with_audio, user: user)
      expect { check_in.save! }
        .not_to exceed_query_count(10)
    end
  end

  describe 'validating a near-limit photo (10 MB)' do
    it 'performs within acceptable time' do
      check_in = build(:check_in, :with_photo, user: user)
      allow(check_in.media.blob).to receive(:byte_size).and_return(10.megabytes)
      expect { check_in.valid? }
        .to perform_under(10).ms
    end

    it 'does not issue excessive queries' do
      check_in = build(:check_in, :with_photo, user: user)
      allow(check_in.media.blob).to receive(:byte_size).and_return(10.megabytes)
      expect { check_in.valid? }
        .not_to exceed_query_count(2)
    end
  end

  describe 'validating a near-limit video (50 MB)' do
    it 'performs within acceptable time' do
      check_in = build(:check_in, :with_video, user: user)
      allow(check_in.media.blob).to receive(:byte_size).and_return(50.megabytes)
      expect { check_in.valid? }
        .to perform_under(10).ms
    end

    it 'does not issue excessive queries' do
      check_in = build(:check_in, :with_video, user: user)
      allow(check_in.media.blob).to receive(:byte_size).and_return(50.megabytes)
      expect { check_in.valid? }
        .not_to exceed_query_count(2)
    end
  end

  describe 'loading media URL for a persisted photo check-in' do
    before do
      ActiveStorage::Current.url_options = { host: 'http://localhost:3000' }
    end

    after do
      ActiveStorage::Current.url_options = nil
    end

    it 'performs within acceptable time' do
      check_in = create(:check_in, :with_photo, user: user)
      expect { check_in.reload.media.url }
        .to perform_under(30).ms
    end

    it 'does not issue excessive queries' do
      check_in = create(:check_in, :with_photo, user: user)
      expect { check_in.reload.media.url }
        .not_to exceed_query_count(3)
    end
  end

  describe 'eager-loading 20 check-ins with attachments' do
    before do
      20.times { create(:check_in, :with_photo, user: user) }
    end

    it 'performs within acceptable time' do
      expect { user.check_ins.includes(:goals, media_attachment: :blob).load }
        .to perform_under(100).ms
    end

    it 'does not issue excessive queries' do
      expect { user.check_ins.includes(:goals, media_attachment: :blob).load }
        .not_to exceed_query_count(5)
    end
  end
end
# rubocop:enable RSpec/DescribeClass
