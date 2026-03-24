# frozen_string_literal: true

class UpdateUserSubscriptionForeignKey < ActiveRecord::Migration[8.0]
  def change
    rename_column :user_subscriptions, :users_id, :user_id
  end
end
