# frozen_string_literal: true

class AddReportsCountToCheckIns < ActiveRecord::Migration[8.0]
  def change
    add_column :check_ins, :reports_count, :integer, default: 0, null: false
  end
end
