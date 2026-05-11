# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ResetReminderMailer do
  describe 'reset_email' do
    let(:user) { create(:user, name: 'Test User', email: 'test@example.com') }
    let(:mail) { described_class.reset_email(user) }

    it_behaves_like 'a mailer with default from address'

    it 'renders the headers' do
      expect(mail.subject).to match(/come back/i)
      expect(mail.to).to eq(['test@example.com'])
    end

    it 'renders the body' do
      expect(mail.body.encoded).to match(/Hi Test User/)
      expect(mail.body.encoded).to match(/haven't been around/i)
    end

    context 'when the user has no name' do
      before { user.update!(name: nil) }

      it 'falls back to "there" in the greeting' do
        expect(mail.body.encoded).to match(/Hi there/)
        expect(mail.body.encoded).not_to match(/Hi  /)
      end
    end
  end
end
