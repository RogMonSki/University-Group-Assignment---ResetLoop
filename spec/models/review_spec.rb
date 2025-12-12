# == Schema Information
#
# Table name: reviews
#
#  id           :bigint           not null, primary key
#  name         :string           not null
#  priority     :integer          default(0), not null
#  rating       :integer          not null
#  review       :text             not null
#  review_title :text             not null
#  views        :integer          default(0), not null
#  visibility   :boolean          not null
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

RSpec.describe Review, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
