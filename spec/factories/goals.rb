# == Schema Information
#
# Table name: goals
#
#  id          :bigint           not null, primary key
#  description :text
#  owner_type  :string           not null
#  status      :boolean
#  title       :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  owner_id    :bigint           not null
#
# Indexes
#
#  index_goals_on_owner  (owner_type,owner_id)
#
FactoryBot.define do
  factory :goal do
    title { "MyString" }
    description { "MyText" }
    status { false }
    owner { nil }
  end
end
