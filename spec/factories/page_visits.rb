# frozen_string_literal: true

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
FactoryBot.define do
  factory :page_visit, class: 'Analytics::PageVisit' do
    page_url { '/' }
    ip_address { '127.0.0.1' }
  end
end
