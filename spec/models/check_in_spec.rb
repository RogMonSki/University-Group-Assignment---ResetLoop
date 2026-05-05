# frozen_string_literal: true

# == Schema Information
#
# Table name: check_ins
#
#  id                   :bigint           not null, primary key
#  caption              :text
#  check_in_type        :integer          default("text"), not null
#  flagged_for_deletion :boolean          default(FALSE), not null
#  title                :string           default(""), not null
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#  user_id              :bigint           not null
#
# Indexes
#
#  index_check_ins_on_check_in_type  (check_in_type)
#  index_check_ins_on_created_at     (created_at)
#  index_check_ins_on_user_id        (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
require 'rails_helper'

RSpec.describe CheckIn do
  describe 'associations' do
    it 'belongs to a user' do
      check_in = build(:check_in)
      expect(check_in.user).to be_a(User)
    end

    it 'is invalid without a user' do
      check_in = build(:check_in, user: nil)
      expect(check_in).not_to be_valid
      expect(check_in.errors[:user]).to be_present
    end

    it 'has one attached media' do
      check_in = build(:check_in)
      expect(check_in).to respond_to(:media)
    end

    it 'has many goals through check_in_goals' do
      check_in = create(:check_in, :text)
      goal = create(:goal, :for_charter)
      check_in.goals << goal
      expect(check_in.goals).to include(goal)
    end
  end

  describe 'goal tagging validations' do
    let(:charter) { create(:charter) }
    let(:check_in) { build(:check_in, :text) }

    it 'is valid with up to 3 incomplete goals' do
      goals = create_list(:goal, 3, owner: charter)
      check_in.goals = goals
      expect(check_in).to be_valid
    end

    it 'is invalid with more than 3 goals' do
      goals = create_list(:goal, 4, owner: charter)
      check_in.goals = goals
      expect(check_in).not_to be_valid
      expect(check_in.errors[:goals]).to be_present
    end

    it 'is invalid when tagging a complete goal' do
      complete_goal = create(:goal, :completed, owner: charter)
      check_in.goals = [complete_goal]
      expect(check_in).not_to be_valid
      expect(check_in.errors[:goals]).to be_present
    end

    it 'is valid with no tagged goals' do
      expect(check_in).to be_valid
    end
  end

  describe 'enums' do
    it 'defines check_in_type enum with expected values' do
      expect(described_class.check_in_types).to eq(
        'text' => 0,
        'photo' => 1,
        'video' => 2,
        'voice' => 3
      )
    end

    it 'defaults check_in_type to text' do
      check_in = described_class.new
      expect(check_in.check_in_type).to eq('text')
    end

    it 'can be set to video' do
      check_in = build(:check_in, :video)
      expect(check_in).to be_video
    end

    it 'can be set to photo' do
      check_in = build(:check_in, :photo)
      expect(check_in).to be_photo
    end

    it 'can be set to voice' do
      check_in = build(:check_in, :voice)
      expect(check_in).to be_voice
    end

    it 'can be set to text' do
      check_in = build(:check_in, :text)
      expect(check_in).to be_text
    end
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      check_in = build(:check_in)
      expect(check_in).to be_valid
    end

    it 'is invalid without a title' do
      check_in = build(:check_in, title: nil)
      expect(check_in).not_to be_valid
      expect(check_in.errors[:title]).to be_present
    end

    it 'is invalid with a blank title' do
      check_in = build(:check_in, title: '')
      expect(check_in).not_to be_valid
      expect(check_in.errors[:title]).to be_present
    end

    it 'is valid without a caption' do
      check_in = build(:check_in, :without_caption)
      expect(check_in).to be_valid
    end

    it 'is valid without media attached' do
      check_in = build(:check_in)
      expect(check_in.media).not_to be_attached
      expect(check_in).to be_valid
    end

    it 'defaults flagged_for_deletion to false' do
      check_in = build(:check_in)
      expect(check_in.flagged_for_deletion).to be false
    end
  end

  context 'when photo check-in' do
    it 'is valid with a valid image type and size' do
      check_in = build(:check_in, :with_photo)
      expect(check_in).to be_valid
    end

    it 'is invalid with an incorrect file type' do
      check_in = build(:check_in, check_in_type: 'photo')
      check_in.media.attach(
        io: StringIO.new('fake text content'),
        filename: 'test.txt',
        content_type: 'text/plain'
      )
      expect(check_in).not_to be_valid
      expect(check_in.errors[:media]).to include('must be a JPG, PNG image')
    end

    it 'is invalid if the file size is greater than 10MB' do
      check_in = build(:check_in, :with_photo)
      allow(check_in.media.blob).to receive(:byte_size).and_return(11.megabytes)
      expect(check_in).not_to be_valid
      expect(check_in.errors[:media]).to include('must be less than 10MB')
    end
  end

  describe 'media validations' do
    it 'accepts video/mp4 content type' do
      check_in = build(:check_in, :with_video)
      expect(check_in).to be_valid
    end

    it 'accepts video/quicktime content type' do
      check_in = build(:check_in)
      check_in.media.attach(
        io: Rails.root.join('spec/factories/files/sample_video.mp4').open,
        filename: 'video.mov',
        content_type: 'video/quicktime'
      )
      expect(check_in).to be_valid
    end

    it 'accepts video/x-msvideo content type' do
      check_in = build(:check_in)
      check_in.media.attach(
        io: Rails.root.join('spec/factories/files/sample_video.mp4').open,
        filename: 'video.avi',
        content_type: 'video/x-msvideo'
      )
      expect(check_in).to be_valid
    end

    it 'accepts audio/webm content type' do
      check_in = build(:check_in, :voice)
      check_in.media.attach(
        io: Rails.root.join('spec/factories/files/sample_audio.webm').open,
        filename: 'voice_note.webm',
        content_type: 'audio/webm'
      )
      expect(check_in).to be_valid
    end

    it 'accepts audio/mp4 content type' do
      check_in = build(:check_in, :voice)
      check_in.media.attach(
        io: Rails.root.join('spec/factories/files/sample_audio.webm').open,
        filename: 'voice_note.mp4',
        content_type: 'audio/mp4'
      )
      expect(check_in).to be_valid
    end

    it 'accepts audio/ogg content type' do
      check_in = build(:check_in, :voice)
      check_in.media.attach(
        io: Rails.root.join('spec/factories/files/sample_audio.webm').open,
        filename: 'voice_note.ogg',
        content_type: 'audio/ogg'
      )
      expect(check_in).to be_valid
    end

    it 'accepts video/webm content type' do
      check_in = build(:check_in, :video)
      check_in.media.attach(
        io: Rails.root.join('spec/factories/files/sample_video.mp4').open,
        filename: 'camera_video.webm',
        content_type: 'video/webm'
      )
      expect(check_in).to be_valid
    end

    it 'rejects invalid content types' do
      check_in = build(:check_in)
      check_in.media.attach(
        io: Rails.root.join('spec/factories/files/invalid_file.txt').open,
        filename: 'invalid_file.txt',
        content_type: 'text/plain'
      )
      expect(check_in).not_to be_valid
      expect(check_in.errors[:media]).to include('must be an MP4, MOV, AVI, or WebM video')
    end

    it 'rejects files over 50MB' do
      check_in = build(:check_in, :with_video)
      # Stub byte_size on the attached blob to simulate a large file
      allow(check_in.media).to receive(:byte_size).and_return(51.megabytes)

      expect(check_in).not_to be_valid
      expect(check_in.errors[:media]).to include('must be less than 50MB')
    end
  end

  describe 'scopes' do
    describe '.this_week' do
      it 'includes check-ins from the current week' do
        check_in = create(:check_in, created_at: Time.current)
        expect(described_class.this_week).to include(check_in)
      end

      it 'excludes check-ins from previous weeks' do
        old_check_in = create(:check_in, created_at: 2.weeks.ago)
        expect(described_class.this_week).not_to include(old_check_in)
      end
    end

    describe '.this_month' do
      it 'includes check-ins from the current month' do
        check_in = create(:check_in, created_at: Time.current)
        expect(described_class.this_month).to include(check_in)
      end

      it 'excludes check-ins from previous months' do
        old_check_in = create(:check_in, created_at: 2.months.ago)
        expect(described_class.this_month).not_to include(old_check_in)
      end
    end

    describe '.within_retention' do
      it 'includes check-ins within the given day limit' do
        check_in = create(:check_in, created_at: 6.days.ago)
        expect(described_class.within_retention(7)).to include(check_in)
      end

      it 'excludes check-ins older than the given day limit' do
        old_check_in = create(:check_in, created_at: 8.days.ago)
        expect(described_class.within_retention(7)).not_to include(old_check_in)
      end

      it 'includes older check-ins when the day limit is increased' do
        old_check_in = create(:check_in, created_at: 30.days.ago)
        expect(described_class.within_retention(90)).to include(old_check_in)
      end
    end
  end

  describe 'user association' do
    it 'is destroyed when the user is destroyed' do
      check_in = create(:check_in)
      user = check_in.user
      expect { user.destroy }.to change(described_class, :count).by(-1)
    end

    it 'belongs to the correct user' do
      user = create(:user, :customer)
      check_in = create(:check_in, user: user)
      expect(check_in.user).to eq(user)
    end
  end
end
