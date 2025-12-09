# == Schema Information
#
# Table name: page_visits
#
#  id         :bigint           not null, primary key
#  ip_address :string
#  page_url   :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :integer
#
require 'rails_helper'

RSpec.describe PageVisit, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
