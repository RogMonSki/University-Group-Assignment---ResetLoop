# frozen_string_literal: true

class AddResetReminderIndexesToUsers < ActiveRecord::Migration[8.0]
  def change
    add_index :users, :reset_flag, where: 'reset_flag = true', name: 'index_users_on_reset_flag_true'
    add_index :users, %i[reset_flag reset_reminder_sent_at], name: 'index_users_on_reset_flag_and_sent_at'
  end
end
