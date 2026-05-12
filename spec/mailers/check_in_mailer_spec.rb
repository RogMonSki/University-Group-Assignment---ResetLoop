# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CheckInMailer do
  describe '#deletion_notice' do
    let(:customer) { create(:user, :customer) }
    let(:check_in) { create(:check_in, user: customer, title: 'My Daily Check-in') }
    let(:mail) { described_class.deletion_notice(check_in) }

    it_behaves_like 'a mailer with default from address'

    it 'sends an email to the user' do
      expect(mail.to).to eq([customer.email])
      expect(mail.subject).to match(/your check-in has been flagged/i)
    end

    it 'greets the user by name' do
      expect(mail.body.encoded).to match(/Hi #{Regexp.escape(customer.name)}/)
    end

    it 'includes the deletion notice details in the body' do
      body = mail.body.encoded

      expect(body).to include(check_in.title)
      expect(body).to include('flagged for deletion')
      expect(body).to include('permanently removed')
    end

    context 'when the user has no name' do
      before { customer.update!(name: nil) }

      it 'falls back to "there" in the greeting' do
        mail = described_class.deletion_notice(check_in)
        expect(mail.body.encoded).to match(/Hi there/)
        expect(mail.body.encoded).not_to match(/Hi  /)
      end
    end
  end
end
