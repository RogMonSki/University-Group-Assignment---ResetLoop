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
FactoryBot.define do
  factory :interest do
    username { 'MyString' }
    email { 'MyString' }
    phone { 'MyString' }
    details { 'MyText' }
  end
end
