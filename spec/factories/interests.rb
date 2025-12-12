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
FactoryBot.define do
  factory :interest do
    username { "Test User" }
    email { Faker::Internet.email }
    phone { "123-456-7890" }
    details { "Test details" }
    ip_address { "127.0.0.1" }
  end
end
