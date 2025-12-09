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
require 'rails_helper'

RSpec.describe Interest, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
