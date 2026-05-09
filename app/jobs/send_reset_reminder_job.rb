# frozen_string_literal: true

# Sends a reset reminder email to a specific user.
class SendResetReminderJob < ApplicationJob
  queue_as :default

  retry_on Net::SMTPError, Net::OpenTimeout, Net::ReadTimeout,
           wait: :exponentially_longer, attempts: 3

  def perform(user_id)
    user = User.find_by(id: user_id)
    return unless user

    ResetReminderMailer.reset_email(user).deliver_now
  end
end
