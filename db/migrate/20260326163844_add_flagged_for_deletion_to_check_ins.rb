# frozen_string_literal: true

class AddFlaggedForDeletionToCheckIns < ActiveRecord::Migration[8.0]
  def change
    add_column :check_ins, :flagged_for_deletion, :boolean, null: false, default: false
  end
end
