# frozen_string_literal: true

class AddFrequencyToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :reminder_frequency, :string
    add_column :users, :reminder_days, :text
  end
end
