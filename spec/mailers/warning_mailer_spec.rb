# frozen_string_literal: true

require 'rails_helper'

RSpec.describe WarningMailer do
  describe '#warning_notice' do
    let(:customer) { create(:user, :customer) }
    let(:group_name) { 'Test Group' }
    let(:mail) { described_class.warning_notice(customer, group_name) }

    it_behaves_like 'a mailer with default from address'

    it 'sends an email to the user' do
      expect(mail.to).to eq([customer.email])
      expect(mail.subject).to match(/you have received a warning/i)
    end

    it 'greets the user by name' do
      expect(mail.body.encoded).to match(/Hi #{Regexp.escape(customer.name)}/)
    end

    it 'includes the group name and warning details in the body' do
      body = mail.body.encoded

      expect(body).to include(group_name)
      expect(body).to include('received a warning')
    end

    context 'when the user has no name' do
      before { customer.update!(name: nil) }

      it 'falls back to "there" in the greeting' do
        mail = described_class.warning_notice(customer, group_name)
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

    context 'when the group name contains HTML' do
      let(:group_name) { '<img src=x onerror=alert(1)>' }

      it 'escapes HTML in the group name' do
        expect(mail.body.encoded).not_to include('<img')
        expect(mail.body.encoded).to include('&lt;img')
      end
    end

    context 'when the group name contains line breaks' do
      let(:group_name) { "My\r\nGroup" }

      it 'strips line breaks from the subject' do
        expect(mail.subject).not_to include("\r")
        expect(mail.subject).not_to include("\n")
      end
    end
  end

  describe '#removal_notice' do
    let(:customer) { create(:user, :customer) }
    let(:group_name) { 'Test Group' }
    let(:mail) { described_class.removal_notice(customer, group_name) }

    it_behaves_like 'a mailer with default from address'

    it 'sends an email to the user' do
      expect(mail.to).to eq([customer.email])
      expect(mail.subject).to match(/you have been removed/i)
    end

    it 'greets the user by name' do
      expect(mail.body.encoded).to match(/Hi #{Regexp.escape(customer.name)}/)
    end

    it 'includes the group name and removal details in the body' do
      body = mail.body.encoded

      expect(body).to include(group_name)
      expect(body).to include('removed')
    end

    context 'when the user has no name' do
      before { customer.update!(name: nil) }

      it 'falls back to "there" in the greeting' do
        mail = described_class.removal_notice(customer, group_name)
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

    context 'when the group name contains HTML' do
      let(:group_name) { '<img src=x onerror=alert(1)>' }

      it 'escapes HTML in the group name' do
        expect(mail.body.encoded).not_to include('<img')
        expect(mail.body.encoded).to include('&lt;img')
      end
    end

    context 'when the group name contains line breaks' do
      let(:group_name) { "My\r\nGroup" }

      it 'strips line breaks from the subject' do
        expect(mail.subject).not_to include("\r")
        expect(mail.subject).not_to include("\n")
      end
    end
  end
end
