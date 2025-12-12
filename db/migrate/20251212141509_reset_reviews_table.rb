# frozen_string_literal: true

class ResetReviewsTable < ActiveRecord::Migration[8.0]
  def change
    drop_table :reviews, if_exists: true, force: :cascade

    create_table :reviews do |t|
      t.text :review_title, null: false, default: ''
      t.text :review, null: false, default: ''
      t.integer :rating, null: false, default: 0
      t.integer :views, null: false, default: 0
      t.boolean :visibility, null: false, default: false
      t.bigint :user_id, null: false
      t.integer :priority, null: false, default: 0
      t.string :name, null: false

      t.timestamps
    end

    add_index :reviews, :user_id, name: 'index_reviews_on_user_id'
    add_foreign_key :reviews, :users
  end
end
