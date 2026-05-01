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
  class Interest < ApplicationRecord
    self.table_name = 'interests'
  end
end
