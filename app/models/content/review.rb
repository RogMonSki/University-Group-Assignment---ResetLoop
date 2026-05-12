# frozen_string_literal: true

# == Schema Information
#
# Table name: reviews
#
#  id           :bigint           not null, primary key
#  name         :string           not null
#  priority     :integer          default(0), not null
#  rating       :integer          default(0), not null
#  review       :text             default(""), not null
#  review_title :text             default(""), not null
#  views        :integer          default(0), not null
#  visibility   :boolean          default(FALSE), not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  user_id      :bigint           not null
#
# Indexes
#
#  index_reviews_on_user_id  (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
module Content
  # Stores user-submitted reviews with ratings, visibility, and priority ordering.
  class Review < ApplicationRecord
    self.table_name = 'reviews'

    belongs_to :user

    validates :name, presence: true

    def visible?
      visibility?
    end
  end
end
