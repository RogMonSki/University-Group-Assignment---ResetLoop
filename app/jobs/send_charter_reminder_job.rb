# frozen_string_literal: true

# Sends a charter reminder email to a user.
class SendCharterReminderJob < ApplicationJob
  queue_as :default

  def perform(user_id)
    user = User.find_by(id: user_id)
    return unless user

    GoalReminderMailer.reminder_email(user).deliver_now
  end
end
