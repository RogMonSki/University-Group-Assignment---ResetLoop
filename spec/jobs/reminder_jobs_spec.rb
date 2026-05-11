# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ScheduleDailyRemindersJob do
  before do
    travel_to Time.zone.local(2025, 1, 15, 9, 0, 0) # Wednesday
    ActiveJob::Base.queue_adapter = :test
    ActiveJob::Base.queue_adapter.enqueued_jobs.clear
    ActiveJob::Base.queue_adapter.performed_jobs.clear
  end

  let!(:user_with_check_in_reminder) do
    create(:user, reminder_days: ['Wednesday'], reminder_time: '09:00')
  end
  let!(:user_with_charter_reminder) do
    create(:user, charter_reminder_days: ['Wednesday'], charter_reminder_time: '10:00')
  end
  let!(:user_with_no_reminders) do
    create(:user, reminder_days: nil, charter_reminder_days: nil)
  end
  let!(:user_with_wrong_day) do
    create(:user, reminder_days: ['Thursday'], reminder_time: '09:00')
  end

  it 'enqueues a SendUserReminderJob for users with matching check-in reminder days' do
    expected_time = Time.zone.local(2025, 1, 15, 9, 0, 0)
    expect do
      described_class.perform_now
    end.to have_enqueued_job(SendUserReminderJob)
      .with(user_with_check_in_reminder.id)
      .at(expected_time)
      .exactly(:once)
  end

  it 'enqueues a SendCharterReminderJob for users with matching charter reminder days' do
    expected_time = Time.zone.local(2025, 1, 15, 10, 0, 0)
    expect do
      described_class.perform_now
    end.to have_enqueued_job(SendCharterReminderJob)
      .with(user_with_charter_reminder.id)
      .at(expected_time)
      .exactly(:once)
  end

  it 'does not enqueue a check-in reminder for users with no reminder days' do
    expect do
      described_class.perform_now
    end.not_to have_enqueued_job(SendUserReminderJob).with(user_with_no_reminders.id)
  end

  it 'does not enqueue a charter reminder for users with no reminder days' do
    expect do
      described_class.perform_now
    end.not_to have_enqueued_job(SendCharterReminderJob).with(user_with_no_reminders.id)
  end

  it 'does not enqueue for users with empty reminder_days array' do
    user_empty_days = create(:user, reminder_days: [], charter_reminder_days: [])
    expect do
      described_class.perform_now
    end.not_to have_enqueued_job(SendUserReminderJob).with(user_empty_days.id)
  end

  it 'does not enqueue for users with empty charter_reminder_days array' do
    user_empty_charter = create(:user, reminder_days: ['Wednesday'], reminder_time: '09:00',
                                       charter_reminder_days: [], charter_reminder_time: '10:00')
    expect do
      described_class.perform_now
    end.not_to have_enqueued_job(SendCharterReminderJob).with(user_empty_charter.id)
  end

  it 'does not enqueue for users whose reminder day does not match today' do
    expect do
      described_class.perform_now
    end.not_to have_enqueued_job(SendUserReminderJob).with(user_with_wrong_day.id)
  end

  it 'does not enqueue SendCharterReminderJob for users whose charter day does not match' do
    user_wrong_charter_day = create(:user, charter_reminder_days: ['Thursday'], charter_reminder_time: '10:00')
    expect do
      described_class.perform_now
    end.not_to have_enqueued_job(SendCharterReminderJob).with(user_wrong_charter_day.id)
  end
end

RSpec.describe SendUserReminderJob do
  before do
    travel_to Time.zone.local(2025, 1, 15, 9, 0, 0) # Wednesday
    ActiveJob::Base.queue_adapter = :test
    ActiveJob::Base.queue_adapter.enqueued_jobs.clear
    ActiveJob::Base.queue_adapter.performed_jobs.clear
  end

  let!(:user_with_reminder) do
    create(:user, reminder_days: ['Wednesday'], reminder_time: '09:00')
  end

  it 'sends a check-in reminder email' do
    expect do
      described_class.perform_now(user_with_reminder.id)
    end.to change { ActionMailer::Base.deliveries.count }.by(1)

    last_email = ActionMailer::Base.deliveries.last
    expect(last_email.to).to eq([user_with_reminder.email])
  end

  it 'does NOT send an email if the user HAS already checked in today' do
    create(:check_in, user: user_with_reminder)

    expect do
      described_class.perform_now(user_with_reminder.id)
    end.not_to(change { ActionMailer::Base.deliveries.count })
  end

  it 'sends an email if user checked in yesterday but not today' do
    create(:check_in, user: user_with_reminder, created_at: 1.day.ago)

    expect do
      described_class.perform_now(user_with_reminder.id)
    end.to change { ActionMailer::Base.deliveries.count }.by(1)
  end

  it 'does not send if user not found' do
    expect do
      described_class.perform_now(0)
    end.not_to(change { ActionMailer::Base.deliveries.count })
  end
end

RSpec.describe SendCharterReminderJob do
  before do
    travel_to Time.zone.local(2025, 1, 15, 9, 0, 0) # Wednesday
    ActiveJob::Base.queue_adapter = :test
    ActiveJob::Base.queue_adapter.enqueued_jobs.clear
    ActiveJob::Base.queue_adapter.performed_jobs.clear
  end

  let!(:user_with_charter_reminder) do
    user = create(:user, charter_reminder_days: ['Wednesday'], charter_reminder_time: '10:00')
    charter = create(:charter, :solo, user: user)
    create(:goal, owner: charter, status: false)
    user
  end

  it 'sends a charter reminder email when the user has incomplete goals' do
    expect do
      described_class.perform_now(user_with_charter_reminder.id)
    end.to change { ActionMailer::Base.deliveries.count }.by(1)

    last_email = ActionMailer::Base.deliveries.last
    expect(last_email.to).to eq([user_with_charter_reminder.email])
  end

  it 'sends an email even if the user HAS already checked in today' do
    create(:check_in, user: user_with_charter_reminder)

    expect do
      described_class.perform_now(user_with_charter_reminder.id)
    end.to change { ActionMailer::Base.deliveries.count }.by(1)
  end

  it 'does not send if all charter goals are complete' do
    user = create(:user, charter_reminder_days: ['Wednesday'], charter_reminder_time: '10:00')
    charter = create(:charter, :solo, user: user)
    create(:goal, owner: charter, status: true)

    expect do
      described_class.perform_now(user.id)
    end.not_to(change { ActionMailer::Base.deliveries.count })
  end

  it 'does not send if user has no charters' do
    user = create(:user, charter_reminder_days: ['Wednesday'], charter_reminder_time: '10:00')

    expect do
      described_class.perform_now(user.id)
    end.not_to(change { ActionMailer::Base.deliveries.count })
  end

  it 'does not send if user not found' do
    expect do
      described_class.perform_now(0)
    end.not_to(change { ActionMailer::Base.deliveries.count })
  end
end
