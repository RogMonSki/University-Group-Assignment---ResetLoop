# frozen_string_literal: true

# Preview all emails at http://localhost:3000/rails/mailers/goal_reminder_mailer
class GoalReminderMailerPreview < ActionMailer::Preview
  def reminder_email
    user = User.first || User.new(name: 'Preview User', email: 'preview@example.com')
    GoalReminderMailer.reminder_email(user)
  end
end
