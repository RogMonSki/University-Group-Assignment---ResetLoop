# frozen_string_literal: true

class AddCharterRemindersRemoveFrequencyAndEnabled < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :charter_reminder_days, :text
    add_column :users, :charter_reminder_time, :time
    remove_column :users, :reminder_frequency, :string
    remove_column :users, :reminder_enabled, :boolean
  end
end
