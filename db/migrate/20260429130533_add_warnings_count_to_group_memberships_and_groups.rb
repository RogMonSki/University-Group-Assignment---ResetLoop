# frozen_string_literal: true

class AddWarningsCountToGroupMembershipsAndGroups < ActiveRecord::Migration[8.0]
  def change
    add_column :group_memberships, :warnings_count, :integer, default: 0, null: false
    add_column :groups, :leader_warnings_count, :integer, default: 0, null: false
  end
end
