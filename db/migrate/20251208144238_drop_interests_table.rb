# frozen_string_literal: true

class DropInterestsTable < ActiveRecord::Migration[8.0]
  def change
    drop_table :interests, if_exists: true
  end
end
