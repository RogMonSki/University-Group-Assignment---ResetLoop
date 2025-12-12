# frozen_string_literal: true

class CreateInterests < ActiveRecord::Migration[8.0]
  def change
    create_table :interests do |t|
      t.string :username
      t.string :email
      t.string :phone
      t.text :details

      t.timestamps
    end
  end
end
