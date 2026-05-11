# frozen_string_literal: true

# == Schema Information
#
# Table name: interests
#
#  id         :bigint           not null, primary key
#  details    :text
#  email      :string
#  ip_address :string
#  phone      :string
#  username   :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
module Content
  # Stores user interest submissions with contact details and IP tracking.
  class Interest < ApplicationRecord
    self.table_name = 'interests'

    validates :email, presence: true
  end
end
