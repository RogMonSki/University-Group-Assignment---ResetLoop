# frozen_string_literal: true

class AddVisibleAndClicksToFaq < ActiveRecord::Migration[8.0]
  def change
    add_column :faqs, :visible, :boolean, default: true
    add_column :faqs, :clicks, :integer, default: 0
  end
end
