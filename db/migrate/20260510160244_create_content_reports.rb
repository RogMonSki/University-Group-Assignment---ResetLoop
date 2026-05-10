# frozen_string_literal: true

class CreateContentReports < ActiveRecord::Migration[8.0]
  def change
    create_table :content_reports do |t|
      t.references :check_in, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end

    add_index :content_reports, %i[check_in_id user_id], unique: true
  end
end
