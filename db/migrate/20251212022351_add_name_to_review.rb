class AddNameToReview < ActiveRecord::Migration[8.0]
  def change 
    change_table :reviews do |t|
      t.string :name, null: false
    end
  end
end
