class AddVisibleAndClicksToFaq < ActiveRecord::Migration[8.0]
  def change
    add_column :faq, :visible, :boolean, default: true
    add_column :faq, :clicks, :integer, default: 0
  end
end
