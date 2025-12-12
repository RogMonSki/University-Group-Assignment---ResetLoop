class CreateReviews < ActiveRecord::Migration[8.0]
  def change
    create_table :reviews do |t|
      t.text :review_title, null: false
      t.text :review, null: false
     
      t.integer :rating, null: false # 1-5
      t.integer :views, null: false, default: 0
      t.boolean :visibility, null: false
      t.references :user, null: false, foreign_key: true
     
      t.integer :priority, null: false, default: 0 # 1, 2, 3 for the landing page (order). any reviews with priority zero get placed on the modal
      t.timestamps
    end
  end
end
