class SendUserReminderJob < ApplicationJob
  queue_as :default

  def perform(user_id)
    user = User.find_by(id: user_id)
    return unless user

    # Double-check: Have they already checked in today?
    has_checked_in_today = user.check_ins.where(created_at: Time.current.beginning_of_day..).exists?
    
    # Only send the email if they haven't checked in yet
    unless has_checked_in_today
      GoalReminderMailer.reminder_email(user).deliver_now
    end
  end
end
