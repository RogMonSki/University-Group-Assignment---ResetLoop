# frozen_string_literal: true

class DropUserTable < ActiveRecord::Migration[8.0]
  def up
    drop_table :user, if_exists: true
  end

  def down
    create_table :user do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.string :role, null: false
      t.string :encrypted_password, default: ''
      t.string :registered_interest, default: 'f'
      t.timestamps
    end
  end
end
