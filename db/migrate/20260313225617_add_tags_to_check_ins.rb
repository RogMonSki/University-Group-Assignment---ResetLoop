# frozen_string_literal: true

class AddTagsToCheckIns < ActiveRecord::Migration[8.0]
  def change
    add_column :check_ins, :tags, :string
  end
end
