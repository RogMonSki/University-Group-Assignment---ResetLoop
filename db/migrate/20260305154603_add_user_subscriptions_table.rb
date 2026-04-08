# frozen_string_literal: true

class AddUserSubscriptionsTable < ActiveRecord::Migration[8.0]
  def change
    create_table :user_subscriptions do |t|
      t.references :users, null: false, foreign_key: true
      t.string :plan_name, null: false
      t.datetime :started_at, null: false
      t.datetime :expires_at, null: false
      t.boolean :active, null: false, default: true

      t.timestamps
    end
  end
end
