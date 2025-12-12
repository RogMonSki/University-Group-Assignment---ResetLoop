# frozen_string_literal: true

class AddUserIdToPageVisits < ActiveRecord::Migration[8.0]
  def change
    add_column :page_visits, :user_id, :integer
  end
end
