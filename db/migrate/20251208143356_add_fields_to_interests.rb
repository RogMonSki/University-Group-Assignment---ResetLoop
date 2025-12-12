# frozen_string_literal: true

class AddFieldsToInterests < ActiveRecord::Migration[8.0]
  def change
    add_column :interests, :username, :string
    add_column :interests, :email, :string
    add_column :interests, :phone, :string
    add_column :interests, :details, :text
  end
end
