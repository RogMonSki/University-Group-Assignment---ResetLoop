# frozen_string_literal: true

require 'rails_helper'

RSpec.describe GoalReminderMailer do
  describe 'reminder_email' do
    let(:user) { create(:user, name: 'Test User', email: 'test@example.com') }
    let(:charter) { create(:charter, :solo, user: user, name: 'My Charter') }
    let(:mail) { described_class.reminder_email(user) }

    before do
      create(:goal, owner: charter, title: 'Exercise daily', status: false)
    end

    it 'has a dynamic subject based on incomplete goals' do
      expect(mail.subject).to eq('You have 1 incomplete goal to work on')
    end

    it 'renders the headers' do
      expect(mail.to).to eq(['test@example.com'])
      expect(mail.from).to eq(['no-reply@sheffield.ac.uk'])
    end

    it 'renders the body with incomplete goals' do
      expect(mail.body.encoded).to match('Hi Test User')
      expect(mail.body.encoded).to match('incomplete goals to keep you on track')
      expect(mail.body.encoded).to match('Exercise daily')
      expect(mail.body.encoded).to match('My Charter')
      expect(mail.body.encoded).to match('Check In Now')
    end

    context 'when there are no incomplete goals' do
      before do
        charter.goals.update_all(status: true)
      end

      it 'shows a congratulations subject' do
        expect(mail.subject).to eq('Your goals are looking great!')
      end

      it 'renders the body with positive message' do
        expect(mail.body.encoded).to match('You have no incomplete goals')
      end
    end
  end

  describe 'check_in_reminder' do
    let(:user) { create(:user, name: 'Test User', email: 'test@example.com') }
    let(:mail) { described_class.check_in_reminder(user) }

    it 'renders the headers' do
      expect(mail.subject).to eq("Don't forget to check in today!")
      expect(mail.to).to eq(['test@example.com'])
      expect(mail.from).to eq(['no-reply@sheffield.ac.uk'])
    end

    it 'renders the body' do
      expect(mail.body.encoded).to match('Hi Test User')
      expect(mail.body.encoded).to match('friendly reminder to check in')
      expect(mail.body.encoded).to match('Check In Now')
    end
  end
end
