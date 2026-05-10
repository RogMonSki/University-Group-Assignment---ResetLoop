# frozen_string_literal: true

class AddResetToCharters < ActiveRecord::Migration[8.0]
  def change
    add_column :charters, :reset, :boolean, default: false, null: false
  end
end
