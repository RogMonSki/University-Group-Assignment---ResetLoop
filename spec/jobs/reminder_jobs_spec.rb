# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ScheduleDailyRemindersJob do
  let!(:user_with_reminder) { create(:user, reminder_enabled: true, reminder_days: [Time.current.strftime('%A')]) }
  let!(:user_disabled) { create(:user, reminder_enabled: false) }

  it 'enqueues a SendUserReminderJob for enabled users' do
    ActiveJob::Base.queue_adapter = :test
    expect do
      described_class.perform_now
    end.to have_enqueued_job(SendUserReminderJob).with(user_with_reminder.id)
  end

  it 'does not enqueue for disabled users' do
    ActiveJob::Base.queue_adapter = :test
    expect do
      described_class.perform_now
    end.not_to have_enqueued_job(SendUserReminderJob).with(user_disabled.id)
  end
end

RSpec.describe SendUserReminderJob do
  let!(:user_with_reminder) { create(:user, reminder_enabled: true, reminder_days: [Time.current.strftime('%A')]) }

  it 'sends an email if the user has NOT checked in today' do
    expect do
      described_class.perform_now(user_with_reminder.id)
    end.to change { ActionMailer::Base.deliveries.count }.by(1)
  end

  it 'does NOT send an email if the user HAS already checked in today' do
    create(:check_in, user: user_with_reminder)

    expect do
      described_class.perform_now(user_with_reminder.id)
    end.not_to(change { ActionMailer::Base.deliveries.count })
  end
end
