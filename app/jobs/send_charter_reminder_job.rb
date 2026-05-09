# frozen_string_literal: true

# Sends a charter reminder email to a user.
class SendCharterReminderJob < ApplicationJob
  queue_as :default

  def perform(user_id)
    user = User.find_by(id: user_id)
    return unless user
    return unless has_incomplete_goals?(user)

    GoalReminderMailer.reminder_email(user).deliver_now
  end

  private

  def has_incomplete_goals?(user)
    charter_ids = user.all_charters.map(&:id)
    return false if charter_ids.empty?

    Goal.incomplete.exists?(owner_type: 'Charter', owner_id: charter_ids)
  end
end
