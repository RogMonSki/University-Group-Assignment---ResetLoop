# frozen_string_literal: true

class AddDefaultToCharterReminderTime < ActiveRecord::Migration[8.0]
  def change
    change_column_default :users, :charter_reminder_time, from: nil, to: '2000-01-01 09:00:00'
  end
end
