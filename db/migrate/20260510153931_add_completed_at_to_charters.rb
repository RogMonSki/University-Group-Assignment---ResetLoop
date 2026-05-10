# frozen_string_literal: true

class AddCompletedAtToCharters < ActiveRecord::Migration[8.0]
  def change
    add_column :charters, :completed_at, :datetime
    add_index :charters, :completed_at
  end
end
