# frozen_string_literal: true

# Schedules daily reminder emails for users based on their reminder day preferences.
class ScheduleDailyRemindersJob < ApplicationJob
  queue_as :default

  def perform
    today_name = Time.current.strftime('%A')

    schedule_check_in_reminders(today_name)
    schedule_charter_reminders(today_name)
  end

  private

  def schedule_check_in_reminders(today_name)
    User.where(
      'reminder_days IS NOT NULL AND reminder_days != ? AND reminder_days != ?',
      '[]', ''
    ).find_each do |user|
      next if skip_user?(user.reminder_days, today_name)

      schedule_job(SendUserReminderJob, user, user.reminder_time)
    end
  end

  def schedule_charter_reminders(today_name)
    User.where(
      'charter_reminder_days IS NOT NULL AND charter_reminder_days != ? AND charter_reminder_days != ?',
      '[]', ''
    ).find_each do |user|
      next if skip_user?(user.charter_reminder_days, today_name)

      schedule_job(SendCharterReminderJob, user, user.charter_reminder_time)
    end
  end

  def skip_user?(days, today_name)
    days.present? && days.exclude?(today_name)
  end

  def schedule_job(job_class, user, reminder_time)
    reminder_time_today = reminder_time.change(
      year: Time.current.year,
      month: Time.current.month,
      day: Time.current.day
    )
    job_class.set(wait_until: reminder_time_today).perform_later(user.id)
  end
end
