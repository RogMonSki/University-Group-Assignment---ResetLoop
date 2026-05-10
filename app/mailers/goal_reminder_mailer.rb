# frozen_string_literal: true

# app/mailers/goal_reminder_mailer.rb
class GoalReminderMailer < ApplicationMailer
  def reminder_email(user)
    @user = user
    @incomplete_goals_by_charter = incomplete_goals_grouped_by_charter
    @total_incomplete = @incomplete_goals_by_charter.sum { |_, data| data[:goals].size }

    mail(
      to: @user.email,
      subject: email_subject
    )
  end

  def check_in_reminder(user)
    @user = user

    mail(
      to: @user.email,
      subject: "Don't forget to check in today!"
    )
  end

  private

  def incomplete_goals_grouped_by_charter
    @user.all_charters.each_with_object({}) do |charter, hash|
      incomplete = charter.goals.incomplete.to_a
      hash[charter.id] = { name: charter.name, goals: incomplete } if incomplete.any?
    end
  end

  def email_subject
    return 'Your goals are looking great!' if @total_incomplete.zero?

    "You have #{@total_incomplete} incomplete #{'goal'.pluralize(@total_incomplete)} to work on"
  end
end
