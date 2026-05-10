# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ScheduleDailyRemindersJob do
  let!(:user_with_check_in_reminder) do
    create(:user, reminder_days: [Time.current.strftime('%A')], reminder_time: '09:00')
  end
  let!(:user_with_charter_reminder) do
    create(:user, charter_reminder_days: [Time.current.strftime('%A')], charter_reminder_time: '10:00')
  end
  let!(:user_with_no_reminders) do
    create(:user, reminder_days: nil, charter_reminder_days: nil)
  end
  let!(:user_with_wrong_day) do
    create(:user, reminder_days: [1.day.from_now.strftime('%A')], reminder_time: '09:00')
  end

  it 'enqueues a SendUserReminderJob for users with matching check-in reminder days' do
    ActiveJob::Base.queue_adapter = :test
    expect do
      described_class.perform_now
    end.to have_enqueued_job(SendUserReminderJob).with(user_with_check_in_reminder.id)
  end

  it 'enqueues a SendCharterReminderJob for users with matching charter reminder days' do
    ActiveJob::Base.queue_adapter = :test
    expect do
      described_class.perform_now
    end.to have_enqueued_job(SendCharterReminderJob).with(user_with_charter_reminder.id)
  end

  it 'does not enqueue for users with no reminder days' do
    ActiveJob::Base.queue_adapter = :test
    expect do
      described_class.perform_now
    end.not_to have_enqueued_job(SendUserReminderJob).with(user_with_no_reminders.id)
  end

  it 'does not enqueue for users with empty reminder_days array' do
    user_empty_days = create(:user, reminder_days: [], charter_reminder_days: [])
    ActiveJob::Base.queue_adapter = :test
    expect do
      described_class.perform_now
    end.not_to have_enqueued_job(SendUserReminderJob).with(user_empty_days.id)
  end

  it 'does not enqueue for users whose reminder day does not match today' do
    ActiveJob::Base.queue_adapter = :test
    expect do
      described_class.perform_now
    end.not_to have_enqueued_job(SendUserReminderJob).with(user_with_wrong_day.id)
  end
end

RSpec.describe SendUserReminderJob do
  let!(:user_with_reminder) do
    create(:user, reminder_days: [Time.current.strftime('%A')], reminder_time: '09:00')
  end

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

RSpec.describe SendCharterReminderJob do
  let!(:user_with_charter_reminder) do
    user = create(:user, charter_reminder_days: [Time.current.strftime('%A')], charter_reminder_time: '10:00')
    charter = create(:charter, :solo, user: user)
    create(:goal, owner: charter, status: false)
    user
  end

  it 'sends an email to the user' do
    expect do
      described_class.perform_now(user_with_charter_reminder.id)
    end.to change { ActionMailer::Base.deliveries.count }.by(1)
  end

  it 'sends an email even if the user HAS already checked in today' do
    create(:check_in, user: user_with_charter_reminder)

    expect do
      described_class.perform_now(user_with_charter_reminder.id)
    end.to change { ActionMailer::Base.deliveries.count }.by(1)
  end
end
