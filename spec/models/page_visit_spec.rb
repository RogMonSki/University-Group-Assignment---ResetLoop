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
  it "records IP and URL" do
    visit = build(:page_visit)
    expect(visit).to be_valid
  end
end
