# frozen_string_literal: true

class AddDefaultStatusToGoals < ActiveRecord::Migration[8.0]
  def change
    change_column_default :goals, :status, from: nil, to: false
  end
end
