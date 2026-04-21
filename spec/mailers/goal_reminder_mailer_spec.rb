# frozen_string_literal: true

require 'rails_helper'

RSpec.describe GoalReminderMailer do
  describe 'reminder_email' do
    let(:user) { create(:user, name: 'Test User', email: 'test@example.com') }
    let(:mail) { described_class.reminder_email(user) }

    it 'renders the headers' do
      expect(mail.subject).to eq("Don't forget to check in today!")
      expect(mail.to).to eq(['test@example.com'])
      expect(mail.from).to eq(['no-reply@sheffield.ac.uk'])
    end

    it 'renders the body' do
      expect(mail.body.encoded).to match('Hi Test User')
      expect(mail.body.encoded).to match('This is your friendly reminder')
      expect(mail.body.encoded).to match('Check In Now')
    end
  end
end
