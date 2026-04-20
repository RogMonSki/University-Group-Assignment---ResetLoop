# frozen_string_literal: true

# Schedules daily reminder emails for users who have enabled reminders.
class ScheduleDailyRemindersJob < ApplicationJob
  queue_as :default

  def perform
    today_name = Time.current.strftime('%A')
    User.where(reminder_enabled: true).find_each do |user|
      next if skip_user?(user, today_name)

      schedule_reminder(user)
    end
  end

  private

  def skip_user?(user, today_name)
    user.reminder_days.present? && user.reminder_days.exclude?(today_name)
  end

  def schedule_reminder(user)
    reminder_time_today = user.reminder_time.change(
      year: Time.current.year,
      month: Time.current.month,
      day: Time.current.day
    )
    SendUserReminderJob.set(wait_until: reminder_time_today).perform_later(user.id)
  end
end
