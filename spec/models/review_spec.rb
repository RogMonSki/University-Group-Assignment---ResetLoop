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
require 'rails_helper'

RSpec.describe Content::Review do
  let(:user) { create(:user, :customer) }

  describe 'associations' do
    it 'belongs to a user' do
      review = build(:review, user: user)
      expect(review.user).to eq(user)
    end
  end

  describe 'creating reviews' do
    let(:valid_attributes) do
      {
        user: user,
        name: 'Test User',
        review_title: 'Great Product',
        review: 'This is an excellent product.',
        rating: 5,
        visibility: true
      }
    end

    it 'can be created with valid attributes' do
      review = build(:review, valid_attributes)
      expect(review.save).to be true
    end

    it 'requires a user' do
      review = build(:review, valid_attributes.merge(user: nil))
      expect(review).not_to be_valid
    end
  end

  describe 'defaults' do
    it 'defaults priority to 0' do
      review = create(:review,
                      user: user,
                      name: 'Test',
                      review_title: 'Title',
                      review: 'Content',
                      rating: 5,
                      visibility: true)
      expect(review.priority).to eq(0)
    end

    it 'defaults views to 0' do
      review = create(:review,
                      user: user,
                      name: 'Test',
                      review_title: 'Title',
                      review: 'Content',
                      rating: 5,
                      visibility: true)
      expect(review.views).to eq(0)
    end
  end

  describe '#visible?' do
    it 'returns true when visibility is true' do
      review = build(:review, visibility: true)
      expect(review.visible?).to be true
    end

    it 'returns false when visibility is false' do
      review = build(:review, visibility: false)
      expect(review.visible?).to be false
    end
  end

  describe 'incrementing views' do
    let(:review) do
      create(:review,
             user: user,
             name: 'Test',
             review_title: 'Title',
             review: 'Content',
             rating: 5,
             visibility: true)
    end

    it 'can increment views' do
      expect { review.increment!(:views) }.to change(review, :views).by(1)
    end
  end
end
