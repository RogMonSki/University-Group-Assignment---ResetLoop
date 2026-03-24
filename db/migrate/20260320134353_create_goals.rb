# frozen_string_literal: true

class CreateGoals < ActiveRecord::Migration[8.0]
  def change
    create_table :goals do |t|
      t.string :title
      t.text :description
      t.boolean :status
      t.references :owner, polymorphic: true, null: false

      t.timestamps
    end
  end
end
