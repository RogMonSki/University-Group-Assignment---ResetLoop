# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CharterMailer, type: :mailer do
  describe '#deletion_notice' do
    let(:customer) { create(:user, :customer) }
    let(:charter_name) { "#{customer.name} Charter" }

    it 'sends an email to the user' do
      mail = described_class.deletion_notice(customer, charter_name)

      expect(mail.to).to eq([customer.email])
      expect(mail.subject).to eq('Your charter has been deleted')
    end

    it 'includes the charter name in the body' do
      mail = described_class.deletion_notice(customer, charter_name)
      body = mail.body.encoded

      expect(body).to include(charter_name)
    end

  end
end
