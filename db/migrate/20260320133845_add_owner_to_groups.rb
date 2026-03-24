# frozen_string_literal: true

class AddOwnerToGroups < ActiveRecord::Migration[8.0]
  def change
    add_reference :groups, :owner, foreign_key: { to_table: :users }, index: true
  end
end
