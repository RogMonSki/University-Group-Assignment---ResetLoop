# frozen_string_literal: true

# Tracks user reports of inappropriate check-in content.
# == Schema Information
#
# Table name: content_reports
#
#  id          :bigint           not null, primary key
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  check_in_id :bigint           not null
#  user_id     :bigint           not null
#
# Indexes
#
#  index_content_reports_on_check_in_id              (check_in_id)
#  index_content_reports_on_check_in_id_and_user_id  (check_in_id,user_id) UNIQUE
#  index_content_reports_on_user_id                  (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (check_in_id => check_ins.id)
#  fk_rails_...  (user_id => users.id)
#
class ContentReport < ApplicationRecord
  belongs_to :check_in
  belongs_to :user

  validates :user_id, uniqueness: { scope: :check_in_id }
end
