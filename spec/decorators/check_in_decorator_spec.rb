# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CheckInDecorator do
  let(:created_at) { Time.zone.local(2026, 5, 13, 15, 45) }
  let(:check_in) { create(:check_in, :video, title: 'Video Title', caption: 'My video', created_at: created_at) }
  let(:decorator) { described_class.new(check_in) }

  describe '#display_type' do
    it 'capitalizes the check-in type' do
      expect(decorator.display_type).to eq('Video')
    end
  end

  describe '#feed_icon_class' do
    it 'returns the existing feed icon classes for the type' do
      expect(decorator.feed_icon_class).to eq('bi-camera-video-fill fs-4 text-primary')
    end
  end

  describe '#admin_type_badge_class' do
    it 'returns the existing admin badge classes for the type' do
      expect(decorator.admin_type_badge_class).to eq('bg-danger')
    end
  end

  describe 'date formatting' do
    it 'formats feed timestamps using the existing format' do
      expect(decorator.feed_timestamp).to eq('May 13, 2026 at 03:45 PM')
    end

    it 'formats display dates using the existing reset popup format' do
      expect(decorator.display_date).to eq('May 13, 2026')
    end

    it 'formats admin times and dates using the existing formats' do
      expect(decorator.admin_time).to eq('15:45')
      expect(decorator.admin_date).to eq('May 13')
    end
  end

  describe '#title_preview' do
    it 'truncates the title to the existing reset popup length' do
      check_in.title = 'A title that is definitely longer than forty characters'
      expect(decorator.title_preview).to eq(ActionController::Base.helpers.truncate(check_in.title, length: 40))
    end
  end

  describe '#report_warning_row_class' do
    it 'returns table-warning when the report threshold is reached' do
      check_in.reports_count = CheckIn::REPORT_THRESHOLD
      expect(decorator.report_warning_row_class).to eq('table-warning')
    end

    it 'returns nil below the report threshold' do
      check_in.reports_count = CheckIn::REPORT_THRESHOLD - 1
      expect(decorator.report_warning_row_class).to be_nil
    end
  end

  describe 'flag action display' do
    it 'returns delete display values when not flagged' do
      check_in.flagged_for_deletion = false
      expect(decorator.flag_button_class).to eq('btn-outline-danger')
      expect(decorator.flag_icon_class).to eq('bi bi-trash me-1')
      expect(decorator.flag_label).to eq('Delete')
    end

    it 'returns restore display values when flagged' do
      check_in.flagged_for_deletion = true
      expect(decorator.flag_button_class).to eq('btn-outline-warning')
      expect(decorator.flag_icon_class).to eq('bi bi-arrow-counterclockwise me-1')
      expect(decorator.flag_label).to eq('Restore')
    end
  end

  describe '#media_url' do
    it 'returns nil when no media is attached' do
      expect(decorator.media_url).to be_nil
    end
  end

  describe '#feed_json' do
    it 'returns the existing check-in JSON shape' do
      goal = create(:goal, :for_charter)
      check_in.goals << goal

      expect(decorator.feed_json).to eq(
        id: check_in.id,
        check_in_type: 'video',
        title: 'Video Title',
        caption: 'My video',
        created_at: 'May 13, 2026 at 03:45 PM',
        media_url: nil,
        goals: [{ id: goal.id, title: goal.title }]
      )
    end
  end
end
