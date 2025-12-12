# frozen_string_literal: true

class AddAhoyVisitToUsers < ActiveRecord::Migration[7.0]
  def change
    add_reference :users,
                  :ahoy_visit,
                  foreign_key: { to_table: :ahoy_visits },
                  null: true
  end
end
