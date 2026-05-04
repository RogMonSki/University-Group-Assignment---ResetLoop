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
require 'rails_helper'

RSpec.describe Content::Interest do
  describe 'attributes' do
    it 'can be created with valid attributes' do
      interest = build(:interest,
                       username: 'testuser',
                       email: 'test@example.com',
                       phone: '1234567890',
                       details: 'Interested in the product',
                       ip_address: '127.0.0.1')
      expect(interest).to be_valid
    end

    it 'stores email correctly' do
      interest = create(:interest, email: 'test@example.com')
      expect(interest.email).to eq('test@example.com')
    end

    it 'stores username correctly' do
      interest = create(:interest, username: 'testuser')
      expect(interest.username).to eq('testuser')
    end

    it 'stores phone correctly' do
      interest = create(:interest, phone: '555-1234')
      expect(interest.phone).to eq('555-1234')
    end

    it 'stores details correctly' do
      interest = create(:interest, details: 'Some details')
      expect(interest.details).to eq('Some details')
    end

    it 'stores ip_address correctly' do
      interest = create(:interest, ip_address: '192.168.1.1')
      expect(interest.ip_address).to eq('192.168.1.1')
    end
  end

  describe 'timestamps' do
    it 'sets created_at on creation' do
      interest = create(:interest, email: 'test@example.com')
      expect(interest.created_at).to be_present
    end
  end
end
