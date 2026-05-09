# frozen_string_literal: true

# Schedules reset reminder emails for users who have been inactive for 7+ days.
# Re-activates users who have logged in since being flagged.
class ScheduleResetRemindersJob < ApplicationJob
  queue_as :default

  ADVISORY_LOCK_KEY = 'schedule_reset_reminders_job'

  def perform
    with_advisory_lock do
      reactivate_returning_users
      flag_newly_inactive_users
      schedule_weekly_reminders
    end
  end

  private

  def with_advisory_lock
    lock_id = Zlib.crc32(ADVISORY_LOCK_KEY)
    conn = ActiveRecord::Base.connection.raw_connection
    conn.exec_params('SELECT pg_advisory_lock($1)', [lock_id])
    yield
  ensure
    conn&.exec_params('SELECT pg_advisory_unlock($1)', [lock_id])
  end

  def reactivate_returning_users
    User.reactivable_after_reset.find_each do |user|
      user.update!(reset_flag: false, reset_reminder_sent_at: nil)
    end
  end

  def flag_newly_inactive_users
    User.inactive_for_reset.find_each do |user|
      SendResetReminderJob.perform_later(user.id)
      user.update!(reset_flag: true, reset_reminder_sent_at: Time.current)
    end
  end

  def schedule_weekly_reminders
    User.due_for_weekly_reset_reminder.find_each do |user|
      SendResetReminderJob.perform_later(user.id)
      user.update!(reset_reminder_sent_at: Time.current)
    end
  end
end
