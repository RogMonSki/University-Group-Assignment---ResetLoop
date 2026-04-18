class ScheduleDailyRemindersJob < ApplicationJob
  queue_as :default

  def perform
    today_name = Time.current.strftime("%A")

    User.where(reminder_enabled: true).find_each do |user|
      # Skip if they have specific days set, and today isn't one of them
      next if user.reminder_days.present? && user.reminder_days.exclude?(today_name)

      # Map their stored reminder_time to today's date
      reminder_time_today = user.reminder_time.change(
        year: Time.current.year,
        month: Time.current.month,
        day: Time.current.day
      )

      # Schedule the email to go out at their specific time today via DelayedJob
      SendUserReminderJob.set(wait_until: reminder_time_today).perform_later(user.id)
    end
  end
end
