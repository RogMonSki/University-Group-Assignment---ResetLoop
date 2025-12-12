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
RSpec.describe Interest, type: :model do
  it "is valid with valid attributes" do
    expect(build(:interest)).to be_valid
  end

  it "is invalid without email" do
    expect(build(:interest, email: nil)).not_to be_valid
  end
end
