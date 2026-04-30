# frozen_string_literal: true

class RestructureGroupsToCharters < ActiveRecord::Migration[8.0]
  # rubocop:disable Metrics/AbcSize -- irreversible migration script; complexity is expected
  def up
    execute 'DELETE FROM check_in_goals'
    execute 'DELETE FROM goals'
    drop_table :groups

    # Create groups first — charters.group_id FKs into groups
    create_table :groups do |t|
      t.string :name, null: false
      t.bigint :owner_id, null: false
      t.integer :user_count, null: false, default: 1
      t.string :invite_token
      t.timestamps
    end
    add_index :groups, :owner_id
    add_index :groups, :invite_token, unique: true
    add_foreign_key :groups, :users, column: :owner_id

    create_table :charters do |t|
      t.string :name, null: false
      t.boolean :solo, null: false, default: false
      t.references :user, null: true, foreign_key: true
      t.references :group, null: true, foreign_key: true
      t.timestamps
    end

    create_table :group_memberships do |t|
      t.references :group, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.timestamps
    end
    add_index :group_memberships, %i[group_id user_id], unique: true
  end
  # rubocop:enable Metrics/AbcSize

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
