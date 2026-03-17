# frozen_string_literal: true

class AddReminderSettingsToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :reminder_enabled, :boolean, default: false
    add_column :users, :reminder_time, :time, default: '09:00:00'
  end
end
