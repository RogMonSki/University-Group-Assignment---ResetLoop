# frozen_string_literal: true

class AddBannedToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :banned, :boolean, default: false, null: false
  end
end
