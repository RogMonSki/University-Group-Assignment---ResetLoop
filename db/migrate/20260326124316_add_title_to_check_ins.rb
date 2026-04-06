# frozen_string_literal: true

class AddTitleToCheckIns < ActiveRecord::Migration[8.0]
  def change
    add_column :check_ins, :title, :string, null: false, default: ''
  end
end
