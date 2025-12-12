# frozen_string_literal: true

class CreatePricingInterests < ActiveRecord::Migration[8.0]
  def change
    create_table :pricing_interests do |t|
      t.string :plan
      t.string :ip_address
      t.string :user_agent

      t.timestamps
    end

    add_index :pricing_interests, :plan
    add_index :pricing_interests, :created_at
  end
end
