# frozen_string_literal: true

class ResetFeatureEventsTable < ActiveRecord::Migration[8.0]
  def change
    drop_table :feature_events, if_exists: true

    create_table :feature_events do |t|
      t.string :feature_name
      t.string :event_type
      t.integer :duration
      t.string :platform

      t.timestamps
    end
  end
end
