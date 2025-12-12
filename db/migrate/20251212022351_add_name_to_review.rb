# frozen_string_literal: true

class AddNameToReview < ActiveRecord::Migration[8.0]
  def change
    change_table :reviews do |t|
      t.string :name, null: false
      t.integer :priority, default: 0, null: false
    end
  end
end
