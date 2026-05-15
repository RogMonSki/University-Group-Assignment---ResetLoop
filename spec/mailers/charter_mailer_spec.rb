# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CharterMailer do
  describe '#deletion_notice' do
    let(:customer) { create(:user, :customer) }
    let(:charter_name) { "#{customer.name} Charter" }
    let(:mail) { described_class.deletion_notice(customer, charter_name) }

    it_behaves_like 'a mailer with default from address'

    it 'sends an email to the user' do
      expect(mail.to).to eq([customer.email])
      expect(mail.subject).to match(/your charter has been deleted/i)
    end

    it 'greets the user by name' do
      expect(mail.body.encoded).to match(/Hi #{Regexp.escape(customer.name)}/)
    end

    it 'includes the deletion notice details in the body' do
      body = mail.body.encoded

      expect(body).to include(charter_name)
      expect(body).to include('has been deleted')
      expect(body).to include('please contact support')
    end

    context 'when the user has no name' do
      before { customer.update!(name: nil) }

      it 'falls back to "there" in the greeting' do
        mail = described_class.deletion_notice(customer, charter_name)
        expect(mail.body.encoded).to match(/Hi there/)
        expect(mail.body.encoded).not_to match(/Hi  /)
      end
    end

    context 'when the user name contains HTML' do
      before { customer.update!(name: '<script>alert(1)</script>') }

      it 'escapes HTML in the greeting' do
        expect(mail.body.encoded).not_to include('<script>')
        expect(mail.body.encoded).to include('&lt;script&gt;')
      end
    end

    context 'when the charter name contains HTML' do
      let(:charter_name) { '<img src=x onerror=alert(1)>' }

      it 'escapes HTML in the charter name' do
        expect(mail.body.encoded).not_to include('<img')
        expect(mail.body.encoded).to include('&lt;img')
      end
    end
  end
end
