# frozen_string_literal: true

class AddResetFlagToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :reset_flag, :boolean, default: false
    add_column :users, :reset_reminder_sent_at, :datetime
  end
end
