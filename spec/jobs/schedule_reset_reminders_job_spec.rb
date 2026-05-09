# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ScheduleResetRemindersJob do
  let!(:inactive_user) { create(:user, :inactive_for_reset) }
  let!(:banned_inactive_user) do
    create(:user, :banned, last_sign_in_at: 8.days.ago, current_sign_in_at: 8.days.ago, reset_flag: false)
  end
  let!(:flagged_user_due) { create(:user, :reset_flagged) }
  let!(:flagged_user_not_due) do
    create(:user, reset_flag: true, reset_reminder_sent_at: 1.day.ago,
                  last_sign_in_at: 10.days.ago, current_sign_in_at: 10.days.ago)
  end
  let!(:returning_user) do
    create(:user, reset_flag: true, reset_reminder_sent_at: 8.days.ago,
                  current_sign_in_at: 1.day.ago, last_sign_in_at: 10.days.ago)
  end

  before do
    ActiveJob::Base.queue_adapter = :test
  end

  it 'enqueues SendResetReminderJob for each inactive user' do
    expect do
      described_class.perform_now
    end.to have_enqueued_job(SendResetReminderJob).with(inactive_user.id).exactly(:once)
  end

  it 'does not enqueue for users who signed in recently' do
    active_user = create(:user, last_sign_in_at: 1.day.ago, current_sign_in_at: 1.day.ago, reset_flag: false)
    expect do
      described_class.perform_now
    end.not_to have_enqueued_job(SendResetReminderJob).with(active_user.id)
  end

  it 'does not enqueue for banned inactive users' do
    expect do
      described_class.perform_now
    end.not_to have_enqueued_job(SendResetReminderJob).with(banned_inactive_user.id)
  end

  it 'sets reset_flag and reset_reminder_sent_at for inactive users' do
    described_class.perform_now
    expect(inactive_user.reload.reset_flag).to be true
    expect(inactive_user.reset_reminder_sent_at).to be_within(5.seconds).of(Time.current)
  end

  it 'enqueues weekly reminder for flagged users due for a reminder' do
    expect do
      described_class.perform_now
    end.to have_enqueued_job(SendResetReminderJob).with(flagged_user_due.id).exactly(:once)
  end

  it 'does not enqueue weekly reminder for flagged users not yet due' do
    expect do
      described_class.perform_now
    end.not_to have_enqueued_job(SendResetReminderJob).with(flagged_user_not_due.id)
  end

  it 'updates reset_reminder_sent_at for flagged users receiving a weekly reminder' do
    described_class.perform_now
    expect(flagged_user_due.reload.reset_reminder_sent_at).to be_within(5.seconds).of(Time.current)
  end

  it 'clears reset_flag for returning users' do
    described_class.perform_now
    expect(returning_user.reload.reset_flag).to be false
    expect(returning_user.reset_reminder_sent_at).to be_nil
  end
end

RSpec.describe SendResetReminderJob do
  let!(:inactive_user) { create(:user, :inactive_for_reset) }

  it 'sends the reset email' do
    described_class.perform_now(inactive_user.id)
    last_email = ActionMailer::Base.deliveries.last
    expect(last_email.to).to eq([inactive_user.email])
    expect(last_email.subject).to eq('We miss you! Come back and check in')
    expect(last_email.body.encoded).to match(inactive_user.name)
  end

  it 'does not send if user not found' do
    expect do
      described_class.perform_now(0)
    end.not_to(change { ActionMailer::Base.deliveries.count })
  end
end
