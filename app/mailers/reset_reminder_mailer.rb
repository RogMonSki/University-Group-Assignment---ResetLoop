# frozen_string_literal: true

# Sends a reset reminder email to encourage inactive users to return.
class ResetReminderMailer < ApplicationMailer
  def reset_email(user)
    @user = user

    mail(
      to: @user.email,
      subject: 'We miss you! Come back and check in'
    )
  end
end
