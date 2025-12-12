# frozen_string_literal: true

class CreatePageVisits < ActiveRecord::Migration[8.0]
  def change
    create_table :page_visits do |t|
      t.string :page_url
      t.string :ip_address

      t.timestamps
    end
  end
end
