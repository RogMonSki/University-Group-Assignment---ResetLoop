# frozen_string_literal: true

class MakeUserIdOptionalInInterests < ActiveRecord::Migration[8.0]
  def change
    change_column_null :interests, :user_id, true
  end
end
