# frozen_string_literal: true

class AddCompletedAtToGoals < ActiveRecord::Migration[8.0]
  def change
    add_column :goals, :completed_at, :datetime
  end
end
