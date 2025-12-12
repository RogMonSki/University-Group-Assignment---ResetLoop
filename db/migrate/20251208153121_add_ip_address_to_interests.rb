# frozen_string_literal: true

class AddIpAddressToInterests < ActiveRecord::Migration[8.0]
  def change
    add_column :interests, :ip_address, :string
  end
end
