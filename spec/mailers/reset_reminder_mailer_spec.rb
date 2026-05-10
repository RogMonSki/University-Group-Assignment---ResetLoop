# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ResetReminderMailer do
  describe 'reset_email' do
    let(:user) { create(:user, name: 'Test User', email: 'test@example.com') }
    let(:mail) { described_class.reset_email(user) }

    it 'renders the headers' do
      expect(mail.subject).to eq('We miss you! Come back and check in')
      expect(mail.to).to eq(['test@example.com'])
      expect(mail.from).to eq(['no-reply@sheffield.ac.uk'])
    end

    it 'renders the body' do
      expect(mail.body.encoded).to match('Hi Test User')
      expect(mail.body.encoded).to match("We noticed you haven't been around lately")
    end
  end
end
