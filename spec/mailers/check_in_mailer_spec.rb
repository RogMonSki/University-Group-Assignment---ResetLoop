# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CheckInMailer, type: :mailer do
  describe '#deletion_notice' do
    let(:customer) { create(:user, :customer) }
    let(:check_in) { create(:check_in, user: customer, title: 'My Daily Check-in') }

    it 'sends an email to the user' do
      mail = described_class.deletion_notice(check_in)

      expect(mail.to).to eq([customer.email])
      expect(mail.subject).to eq('Your check-in has been flagged for deletion')
    end

    it 'includes the check-in title in the body' do
      mail = described_class.deletion_notice(check_in)
      body = mail.body.encoded

      expect(body).to include('My Daily Check-in')
    end
  end
end
