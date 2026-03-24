# frozen_string_literal: true

class AddSubscriptionRelation < ActiveRecord::Migration[8.0]
  def change
    add_reference :users, :user_subscriptions, null: true, foreign_key: true
  end
end
