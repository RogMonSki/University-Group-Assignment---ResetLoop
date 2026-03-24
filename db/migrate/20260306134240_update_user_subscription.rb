# frozen_string_literal: true

class UpdateUserSubscription < ActiveRecord::Migration[8.0]
  def change
    remove_column :user_subscriptions, :plan_name
    add_column :user_subscriptions, :plan_name, :integer, default: 0, null: false
  end
end
