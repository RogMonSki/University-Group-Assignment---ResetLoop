# frozen_string_literal: true

# Sends a reminder email to a user if they haven't already checked in today.
class SendUserReminderJob < ApplicationJob
  queue_as :default

  def perform(user_id)
    user = User.find_by(id: user_id)
    return unless user

    has_checked_in_today = user.check_ins.exists?(created_at: Time.current.beginning_of_day..)
    return if has_checked_in_today

    GoalReminderMailer.check_in_reminder(user).deliver_now
  end
end
