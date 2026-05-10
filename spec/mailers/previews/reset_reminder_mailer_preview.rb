# frozen_string_literal: true

# Preview all emails at http://localhost:3000/rails/mailers/reset_reminder_mailer
class ResetReminderMailerPreview < ActionMailer::Preview
  def reset_email
    user = User.first || User.new(name: 'Preview User', email: 'preview@example.com')
    ResetReminderMailer.reset_email(user)
  end
end
