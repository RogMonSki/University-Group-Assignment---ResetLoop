# frozen_string_literal: true

class CreateCheckInGoals < ActiveRecord::Migration[8.0]
  def change
    create_table :check_in_goals do |t|
      t.references :check_in, null: false, foreign_key: true
      t.references :goal, null: false, foreign_key: true
      t.timestamps
    end

    add_index :check_in_goals, %i[check_in_id goal_id], unique: true
  end
end
