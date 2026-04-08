# frozen_string_literal: true

class CreateCheckIns < ActiveRecord::Migration[8.0]
  def change
    create_table :check_ins do |t|
      t.bigint :user_id, null: false
      t.integer :check_in_type, null: false, default: 0
      t.text :caption

      t.timestamps
    end

    add_index :check_ins, :user_id
    add_index :check_ins, :check_in_type
    add_index :check_ins, :created_at
    add_foreign_key :check_ins, :users
  end
end
