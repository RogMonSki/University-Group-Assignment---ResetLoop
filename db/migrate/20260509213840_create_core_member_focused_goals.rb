# frozen_string_literal: true

class CreateCoreMemberFocusedGoals < ActiveRecord::Migration[8.0]
  def change
    create_table :core_member_focused_goals do |t|
      t.references :group_membership, null: false, foreign_key: true
      t.references :goal, null: false, foreign_key: true
      t.integer :priority, default: 0, null: false

      t.timestamps
    end

    add_index :core_member_focused_goals,
              %i[group_membership_id goal_id],
              unique: true,
              name: 'idx_member_focused_goals_on_membership_and_goal'
  end
end
