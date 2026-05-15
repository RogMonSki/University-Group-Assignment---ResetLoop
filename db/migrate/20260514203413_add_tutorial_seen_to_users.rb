# frozen_string_literal: true

class AddTutorialSeenToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :tutorial_seen, :boolean, default: false, null: false
  end
end
