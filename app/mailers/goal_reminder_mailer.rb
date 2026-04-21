# frozen_string_literal: true

# app/mailers/goal_reminder_mailer.rb
class GoalReminderMailer < ApplicationMailer
  def reminder_email(user)
    @user = user
    # Assuming the user is working towards their first active goal for simplicity
    @goal = @user.owned_groups.first&.goals&.first || Goal.find_by(owner: @user)

    mail(
      to: @user.email,
      subject: "Don't forget to check in today!"
    )
  end
end
